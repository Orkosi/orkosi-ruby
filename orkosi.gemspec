# frozen_string_literal: true

require_relative "lib/orkosi/version"

Gem::Specification.new do |spec|
  spec.name = "orkosi"
  spec.version = Orkosi::VERSION
  spec.authors = ["Orkosi"]
  spec.summary = "The official Ruby library for the Orkosi API."
  spec.description = "The official Ruby library for the Orkosi API: create products, run tasks, publish to " \
                     "social networks and manage ads from your own code."
  spec.license = "MIT"
  spec.homepage = "https://orkosi.com/build-with"
  spec.required_ruby_version = ">= 3.0"

  spec.metadata = {
    "homepage_uri" => spec.homepage,
    "source_code_uri" => "https://github.com/Orkosi/orkosi-ruby",
    "documentation_uri" => "https://orkosi.com/docs",
    "rubygems_mfa_required" => "true"
  }

  spec.files = Dir["lib/**/*.rb"].sort + %w[API.md LICENSE README.md]
  spec.require_paths = ["lib"]
end
