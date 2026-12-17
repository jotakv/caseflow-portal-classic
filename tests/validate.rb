# frozen_string_literal: true

# Offline source checks only. Shopify Liquid exercises portable validation fragments;
# it does not emulate Power Pages authentication, permission rewriting or Dataverse.
gem 'strscan', '3.2.0'
require 'strscan'
require 'yaml'
require 'rexml/document'
require 'liquid'
require 'securerandom'

ROOT = File.expand_path('..', __dir__)
SITE = File.join(ROOT, '.powerpages-site')
UUID = /\A[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\z/i
$checks = 0

def check(name)
  yield
  $checks += 1
  puts "PASS #{name}"
rescue StandardError => e
  warn "FAIL #{name}: #{e.message}"
  exit 1
end

def assert(value, message)
  raise message unless value
end

def source(slug, name)
  File.read(File.join(SITE, 'web-templates', slug, "#{name}.webtemplate.source.html"))
end

def uncomment(text)
  text.gsub(/{%\s*comment\s*%}.*?{%\s*endcomment\s*%}/m, '')
end

def validation_fragment(text, kind)
  pattern = /{%\s*comment\s*%}CF #{kind} VALIDATION START.*?{%\s*endcomment\s*%}(.*?){%\s*comment\s*%}CF #{kind} VALIDATION END/m
  text.match(pattern)&.captures&.first or raise "Missing #{kind} validation fragment"
end

def render(text, variables = {})
  Liquid::Template.parse(text, error_mode: :strict).render!(variables, strict_filters: true)
end

# Parse native tag bodies without claiming to implement their Power Pages behavior.
class NativeExtendsSyntax < Liquid::Tag; end
class NativeBlockSyntax < Liquid::Block; end
class NativeFetchSyntax < Liquid::Block; end
Liquid::Template.register_tag('extends', NativeExtendsSyntax)
Liquid::Template.register_tag('block', NativeBlockSyntax)
Liquid::Template.register_tag('fetchxml', NativeFetchSyntax)

schemas = {
  'webtemplate' => %w[id name],
  'pagetemplate' => %w[description entityname id isdefault name type usewebsiteheaderandfooter webtemplateid],
  'webpage' => %w[displayorder enablerating enabletracking excludefromsearch feedbackpolicy filecontent hiddenfromsitemap id isroot name pagetemplateid parentpageid partialurl publishingstateid rootwebpageid sharedpageconfiguration title webpagelanguageid],
  'webrole' => %w[anonymoususersrole authenticatedusersrole id name],
  'webpagerule' => %w[adx_webpageaccesscontrolrule_webrole id name right scope webpageid],
  'tablepermission' => %w[adx_entitypermission_webrole append appendto contactrelationship create delete entitylogicalname entityname id read scope write],
  'webfile' => %w[annotationid displayorder enabletracking excludefromsearch filename hiddenfromsitemap id isdocument mimetype name objectid objecttypecode parentpageid partialurl publishingstateid],
  'publishingstate' => %w[displayorder id isdefault isvisible name],
  'websitelanguage' => %w[id name portallanguageid publishingstate systemlanguage],
  'sitemarker' => %w[id name pageid],
  'sitesetting' => %w[description id name source value],
  'website' => %w[defaultlanguage id name website_language]
}
metadata = {}
check('YAML parses, fields match the evidenced convention, IDs are unique') do
  Dir.glob(File.join(SITE, '**', '*.yml')).each do |path|
    kind = File.basename(path) == 'website.yml' ? 'website' : File.basename(path).split('.')[-2]
    object = YAML.safe_load(File.read(path), permitted_classes: [], aliases: false)
    assert(object.is_a?(Hash), "Expected mapping: #{path}")
    assert(schemas.key?(kind), "Unexpected metadata type: #{path}")
    assert((object.keys - schemas.fetch(kind)).empty?, "Unsupported field: #{path}")
    assert(object['id'].is_a?(String) && UUID.match?(object['id']), "Invalid ID: #{path}")
    assert(!metadata.key?(object['id']), "Duplicate ID: #{path}")
    metadata[object['id']] = object.merge('_kind' => kind, '_path' => path)
  end
end

by_kind = ->(kind) { metadata.values.select { |o| o['_kind'] == kind } }
check('Every local metadata relationship resolves to the correct resource type') do
  references = {
    'defaultlanguage' => 'websitelanguage',
    'webtemplateid' => 'webtemplate',
    'pagetemplateid' => 'pagetemplate',
    'parentpageid' => 'webpage',
    'rootwebpageid' => 'webpage',
    'webpageid' => 'webpage',
    'pageid' => 'webpage',
    'publishingstateid' => 'publishingstate',
    'publishingstate' => 'publishingstate',
    'webpagelanguageid' => 'websitelanguage'
  }
  metadata.each_value do |o|
    references.each do |key, kind|
      next unless o[key]
      assert(metadata[o[key]] && metadata[o[key]]['_kind'] == kind, "Broken #{key}: #{o['_path']}")
    end
    %w[adx_webpageaccesscontrolrule_webrole adx_entitypermission_webrole].each do |key|
      Array(o[key]).each { |ref| assert(metadata[ref] && metadata[ref]['_kind'] == 'webrole', "Broken role: #{o['_path']}") }
    end
  end
end

role = by_kind.call('webrole').first
check('Only the explicitly assigned applicant role exists') do
  assert(by_kind.call('webrole').length == 1, 'Unexpected roles')
  assert(role['name'] == 'CF External Applicant', 'Wrong role')
  assert(role['anonymoususersrole'] == false, 'Anonymous role')
  assert(role['authenticatedusersrole'] == false, 'Role would be granted to all authenticated users')
end

check('Exactly two least-privilege read permissions with correct scopes and associations') do
  permissions = by_kind.call('tablepermission')
  assert(permissions.length == 2, 'Unexpected permissions')
  assert(permissions.map { |o| o['entitylogicalname'] }.sort == %w[al_request al_requesttype], 'Unexpected table')
  permissions.each do |o|
    assert(o['read'] == true, 'Read missing')
    %w[append appendto create delete write].each { |flag| assert(o[flag] == false, "Unsafe #{flag}") }
    assert(o['adx_entitypermission_webrole'] == [role['id']], 'Wrong permission role')
    if o['entitylogicalname'] == 'al_request'
      assert(o['scope'] == 756150001, 'Request must be Contact scoped')
      assert(o['contactrelationship'] == 'al_contact_request_applicant', 'Wrong applicant relationship')
    else
      assert(o['scope'] == 756150000, 'Request type must be Global scoped')
      assert(!o.key?('contactrelationship'), 'Unexpected request type relationship')
    end
  end
end

pages = by_kind.call('webpage')
roots = pages.select { |o| o['isroot'] }
home = roots.find { |o| o['partialurl'] == '/' }
check('Three native routes, Spanish content pages and public Home') do
  assert(roots.map { |o| o['partialurl'] }.sort == ['/', 'case-details', 'my-cases'], 'Wrong routes')
  assert(home['parentpageid'].nil?, 'Home must be root')
  roots.reject { |o| o == home }.each { |o| assert(o['parentpageid'] == home['id'], 'Wrong page parent') }
  assert(pages.length == 6, 'Expected one Spanish content page per root')
  roots.each do |o|
    localized = pages.select { |p| p['rootwebpageid'] == o['id'] }
    assert(localized.length == 1, 'Missing content page')
    assert(localized.first['_path'].include?('/content-pages/es-ES/'), 'Wrong language directory')
    assert(localized.first['pagetemplateid'] == o['pagetemplateid'], 'Mismatched page template')
    if o != home
      assert(o['excludefromsearch'] == true && localized.first['excludefromsearch'] == true, 'Private page indexed')
    end
  end
  rules = by_kind.call('webpagerule')
  assert(rules.length == 2, 'Expected exactly two page rules')
  assert(rules.map { |o| o['webpageid'] }.sort == roots.reject { |o| o == home }.map { |o| o['id'] }.sort, 'Wrong protected pages')
  rules.each do |o|
    assert(o['right'] == 2 && o['scope'] == 1, 'Expected Restrict Read / All content')
    assert(o['adx_webpageaccesscontrolrule_webrole'] == [role['id']], 'Wrong page role')
  end
end

templates = Dir.glob(File.join(SITE, 'web-templates', '**', '*.source.html'))
check('Exactly five Web Templates, three full-response Page Templates and one stylesheet') do
  assert(templates.length == 5, 'Unexpected Web Templates')
  page_templates = by_kind.call('pagetemplate')
  assert(page_templates.length == 3, 'Unexpected Page Templates')
  page_templates.each do |o|
    assert(o['type'] == 756150001 && o['usewebsiteheaderandfooter'] == false, 'Incorrect rendering mode')
    assert(o['entityname'] == 'adx_webpage', 'Wrong page entity')
    name = metadata.fetch(o['webtemplateid'])['name']
    assert(['CF Home', 'CF My Cases', 'CF Case Details'].include?(name), 'Include-only template used as page')
  end
  assets = by_kind.call('webfile')
  assert(assets.length == 1, 'Unexpected assets')
  css = assets.first
  assert(css['filename'] == 'caseflow.css' && css['mimetype'] == 'text/css', 'Wrong stylesheet')
  assert(css['objectid'] == css['id'] && css['parentpageid'] == home['id'], 'Broken CSS binding')
  assert(UUID.match?(css['annotationid']), 'Invalid annotation ID')
  assert(File.file?(File.join(File.dirname(css['_path']), css['filename'])), 'Missing CSS bytes')
end

check('No application framework, JavaScript, Web API settings or external frontend assets') do
  paths = Dir.glob(File.join(ROOT, '**', '*'), File::FNM_DOTMATCH).select { |p| File.file?(p) && !p.include?('/.git/') }
  forbidden = paths.select { |p| p.end_with?('.ts', '.tsx', '.jsx', '.js') || File.basename(p) == 'package.json' || p.include?('/src/') }
  assert(forbidden.empty?, "Forbidden frontend files: #{forbidden}")
  by_kind.call('sitesetting').each do |o|
    assert(!o['name'].match?(/\A(?:Webapi\/|CodeSite[\/-]Enabled)/i), 'Forbidden setting')
  end
  templates.each do |path|
    text = uncomment(File.read(path))
    assert(!text.match?(/<script\b|<form\b|<input\b|<textarea\b|<button\b/i), "Unexpected interactive markup: #{path}")
    assert(!text.match?(/(?:src|href)\s*=\s*["'](?:https?:)?\/\//i), "External asset: #{path}")
    assert(!text.include?('_api/') && !text.match?(/\bentities\s*\[/), 'Client API or unconstrained entity access')
    assert(!text.match?(/\b(?:ownerid|al_routingkey|al_priority|al_sourcechannel|al_defaultofficerteamid|al_defaultapproverteamid|al_workitem|al_workreport|al_review|al_assignment|al_statushistory|al_communicationlog|al_assignmentrule)\b/), 'Forbidden data access')
  end
  css = File.read(File.join(SITE, 'web-files', 'caseflow.css', 'caseflow.css'))
  assert(!css.match?(/@import|url\(/i), 'Unexpected CSS dependency')
end

check('All dynamic output is escaped; only encoded request IDs appear in detail links') do
  templates.each do |path|
    text = uncomment(File.read(path))
    text.scan(/{{(.*?)}}/m).flatten.each do |expression|
      assert(expression.match?(/\|\s*escape\s*\z/), "Unescaped output in #{path}: #{expression}")
      assert(!expression.match?(/cf_fetch_output|\.xml\b|\.value\b|user\.id/) || expression.strip == 'user.id | escape', 'Diagnostic or internal value output')
      if expression.include?('al_requestid')
        assert(expression.include?('| url_encode | escape'), 'Unencoded identifier')
        assert(text.include?('href="/case-details/?id={{ ' + expression.strip + ' }}"'), 'Identifier displayed outside a URL')
      end
    end
  end
end

check('Portable Liquid syntax parses; native tags remain unexecuted') do
  templates.each { |path| Liquid::Template.parse(File.read(path), error_mode: :strict) }
end

list = source('cf-my-cases', 'CF-My-Cases')
details = source('cf-case-details', 'CF-Case-Details')
status = source('cf-status-label', 'CF-Status-Label')
layout = source('cf-layout', 'CF-Layout')
check('Native inheritance, navigation, accessible table and definition list') do
  %w[Home My-Cases Case-Details].each do |name|
    slug = "cf-#{name.downcase}"
    assert(source(slug, "CF-#{name}").start_with?("{% extends 'CF Layout' %}"), 'Missing shared layout')
  end
  %w[<caption> <thead> <tbody>].each { |tag| assert(list.include?(tag), "Missing #{tag}") }
  assert(list.scan('<th scope="col">').length == 7, 'Missing accessible column headers')
  assert(details.include?('<dl class="case-details">') && details.scan('<dt>').length == 7, 'Incomplete details')
  assert(layout.include?('<html lang="es-ES">') && layout.include?('id="main-content"'), 'Missing semantic layout')
  assert(layout.include?('website.sign_in_url_substitution') && layout.include?('website.sign_out_url_substitution'), 'Unsupported authentication links')
  assert(!layout.match?(/Account\/|\/SignIn|signout/i), 'Hardcoded authentication route')
end

check('FetchXML uses only allowed columns, explicit closing tags and applicant filters') do
  allowed = %w[al_requestid al_requestnumber al_name al_description al_requeststatus al_submittedon al_laststatuschangedon]
  [list, details].each_with_index do |text, index|
    queries = text.scan(/{%\s*fetchxml\s+\w+\s*%}(.*?){%\s*endfetchxml\s*%}/m).flatten
    assert(queries.length == 1, 'Unexpected query count')
    xml = queries.first
    assert(!xml.include?('/>'), 'Self-closing FetchXML tags')
    assert(text.include?("{% if cf_can_view %}"), 'Missing server-side authorization guard')
    assert(text.include?("user.roles contains 'CF External Applicant'"), 'Missing explicit role guard')
    assert(text.include?('{% capture cf_fetch_output %}{% fetchxml'), 'Missing diagnostic capture')
    xml = xml.gsub(/{{\s*user\.id\s*\|\s*escape\s*}}/, 'aaaaaaaa-bbbb-cccc-dddd-eeeeeeeeeeee')
             .gsub(/{{\s*cf_requested_id\s*\|\s*escape\s*}}/, '11111111-2222-3333-4444-555555555555')
             .gsub(/{{\s*cf_page\s*\|\s*escape\s*}}/, '2')
    assert(!xml.include?('{{'), 'Unexpected interpolated value')
    fetch = REXML::Document.new(xml).root
    assert(fetch.name == 'fetch', 'Not FetchXML')
    assert(fetch.attributes['count'] == (index.zero? ? '10' : '1'), 'Wrong page size')
    entity = fetch.elements['entity']
    assert(entity.attributes['name'] == 'al_request', 'Wrong main table')
    names = entity.get_elements('attribute').map { |a| a.attributes['name'] }
    assert((names - allowed).empty? && names.uniq == names, 'Unexpected selected columns')
    assert(entity.get_elements('all-attributes').empty?, 'Unrestricted projection')
    filter = entity.elements['filter']
    assert(filter.attributes['type'] == 'and', 'Filters must be ANDed')
    conditions = filter.get_elements('condition')
    applicant = conditions.find { |c| c.attributes['attribute'] == 'al_applicantcontactid' }
    assert(applicant && applicant.attributes['operator'] == 'eq' && applicant.attributes['value'] == 'aaaaaaaa-bbbb-cccc-dddd-eeeeeeeeeeee', 'Missing user.id isolation')
    if index == 1
      requested = conditions.find { |c| c.attributes['attribute'] == 'al_requestid' }
      assert(conditions.length == 2 && requested && requested.attributes['operator'] == 'eq', 'Missing record isolation')
      assert(text.index('{% if cf_id_valid %}') < text.index('{% fetchxml'), 'Query before GUID validation')
    else
      assert(conditions.length == 1, 'Unexpected search or status filter')
      orders = entity.get_elements('order').map { |o| [o.attributes['attribute'], o.attributes['descending']] }
      assert(orders == [['al_laststatuschangedon', 'true'], ['al_requestid', 'false']], 'Non-deterministic sort')
    end
    joins = entity.get_elements('link-entity')
    assert(joins.length == 1, 'Unexpected join')
    join = joins.first
    assert(join.attributes['name'] == 'al_requesttype' && join.attributes['from'] == 'al_requesttypeid' && join.attributes['to'] == 'al_requesttypeid', 'Wrong type join')
    assert(join.attributes['link-type'] == 'outer', 'Missing types must not hide requests')
    assert(join.get_elements('attribute').map { |a| a.attributes['name'] } == ['al_name'], 'Unexpected type projection')
  end
end

check('Pagination uses the documented collection flag and native page/count contract') do
  assert(list.include?('cf_cases.results.more_records'), 'Missing MoreRecords flag')
  assert(!list.match?(/results\.(?:has_next|next_page|total_pages|has_more)\b/), 'Invented result property')
  assert(list.include?('/my-cases/?page={{ cf_page | minus: 1 | escape }}') && list.include?('/my-cases/?page={{ cf_page | plus: 1 | escape }}'), 'Broken paging URLs')
  assert(list.include?('No tienes expedientes registrados actualmente.'), 'Wrong empty state')
end

check('The actual GUID guard rejects malformed, encoded and injection inputs') do
  fragment = validation_fragment(details, 'GUID') + '{{ cf_id_valid }}'
  samples = [
    nil, '', 'not-a-guid', '1', 'a' * 36, '{11111111-2222-3333-4444-555555555555}',
    '11111111-2222-3333-4444-55555555555g', '11111111-2222-3333-4444-555555555555 ',
    ' 11111111-2222-3333-4444-555555555555', '111111112222-3333-4444-555555555555',
    "11111111-2222-3333-4444-55555555555\n", '11111111-2222-3333-4444-55555555555<',
    '%31111111-2222-3333-4444-555555555555', "x' /><condition attribute='x",
    '１１１１１１１１-2222-3333-4444-555555555555', 'a' * 10_000
  ]
  samples.each do |value|
    assert(render(fragment, 'request' => { 'params' => { 'id' => value } }).strip == 'false', "Accepted malformed GUID: #{value.inspect}")
  end
  100.times do
    value = SecureRandom.uuid
    [value, value.upcase].each do |valid|
      assert(render(fragment, 'request' => { 'params' => { 'id' => valid } }).strip == 'true', 'Rejected canonical GUID')
    end
  end
end

check('The actual page guard bounds work and rejects non-integer input') do
  fragment = validation_fragment(list, 'PAGE') + '{{ cf_page }}'
  { nil => 1, '' => 1, '1' => 1, '10' => 10, '0002' => 2, '5000' => 5000,
    '5001' => 1, '0' => 1, '-1' => 1, '+2' => 1, '2.0' => 1, '2e3' => 1,
    ' 2' => 1, "2\n" => 1, '２' => 1, '2,3' => 1, '999999999999999' => 1,
    '<script>' => 1, "1'/>" => 1 }.each do |value, expected|
    assert(render(fragment, 'request' => { 'params' => { 'page' => value } }).strip == expected.to_s, "Wrong page normalization: #{value.inspect}")
  end
end

check('One status map, twelve explicit TODOs, safe labels and formatted Choice preference') do
  assert(status.scan('TODO: verify in Dataverse').length == 12, 'Missing unconfirmed mapping TODO')
  (templates - [File.join(SITE, 'web-templates/cf-status-label/CF-Status-Label.webtemplate.source.html')]).each do |path|
    assert(!File.read(path).match?(/120910\d{3}/), 'Duplicate mapping')
  end
  assert(render(status, 'status' => { 'value' => 120910000 }).include?('Borrador'), 'Confirmed Draft missing')
  assert(render(status, 'status' => { 'value' => -1, 'label' => '<script>alert(1)</script>' }).include?('Estado no disponible'), 'Unsafe unknown fallback')
  assert(!render(status, 'status' => { 'value' => -1, 'label' => 'al_internal' }).include?('al_internal'), 'Internal label exposed')
  assert(render(status, 'status' => { 'value' => 120910000, 'label' => 'En revisión' }).include?('En revisión'), 'Safe formatted label not preferred')
  assert(render(status, 'status' => nil).include?('Estado no disponible'), 'Missing status fallback')
end

check('One generic details response for all missing or unauthorized records') do
  generic = 'No hemos encontrado el expediente solicitado o no tienes permisos para consultarlo.'
  assert(details.scan(generic).length == 1, 'Inconsistent not-found messages')
  assert(details.include?('{% unless cf_found %}'), 'Generic response not shared')
  assert(details.include?('href="/my-cases/">Volver a mis expedientes'), 'Missing return link')
  assert(!uncomment(details).include?('request.params.contact'), 'Browser contact accepted')
end

language = by_kind.call('websitelanguage').first
check('Spanish language is explicit and unresolved environment binding is documented') do
  assert(language['systemlanguage'] == 3082, 'Wrong LCID')
  assert(by_kind.call('website').first['website_language'] == 3082, 'Wrong website LCID')
  unless language['portallanguageid']
    assert(File.read(language['_path']).include?('TODO:'), 'Missing binding TODO')
    warn 'PENDING: target es-ES Portal Language ID is intentionally unbound; this is not an import-ready export.'
  end
end

if ARGV.include?('--require-bound-language')
  assert(language['portallanguageid'] && UUID.match?(language['portallanguageid']), 'Release blocked: verified target es-ES portallanguageid is missing')
end
puts "#{$checks} source checks passed. No Power Pages or Dataverse connection was made."
