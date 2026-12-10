require_relative "lib/thecore_dataentry_commons/version"

Gem::Specification.new do |spec|
  spec.name        = "thecore_dataentry_commons"
  spec.version     = ThecoreDataentryCommons::VERSION
  spec.authors     = ["Gabriele Tassoni"]
  spec.email       = ["gabriele.tassoni@gmail.com"]
  spec.homepage    = "https://github.com/gabrieletassoni/thecore_dataentry_commons"
  spec.summary     = "Some javascripts and partials to handle DW WS."
  spec.description = "This plugin adds some partials to deal with DataWedge WebSocket."
  spec.license     = "MIT"
  spec.required_ruby_version = ">= 3.1"

  spec.metadata["allowed_push_host"] = "https://rubygems.org"
  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = "https://github.com/gabrieletassoni/thecore_dataentry_commons"
  spec.metadata["changelog_uri"] = "https://github.com/gabrieletassoni/thecore_dataentry_commons/blob/release/3/CHANGELOG.md"

  spec.files = Dir.chdir(File.expand_path(__dir__)) do
    Dir["{app,config,db,lib}/**/*", "MIT-LICENSE", "Rakefile", "README.md", "CHANGELOG.md"]
  end

  spec.add_dependency "rails", ">= 8.1", "< 8.2"
  spec.add_dependency "thecore_ui_rails_admin", "~> 3.0"
  spec.add_dependency "browser", "~> 4.1"
end
