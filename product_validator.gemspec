# frozen_string_literal: true

require_relative "lib/em_product/version"

Gem::Specification.new do |spec|
  spec.name = "product_validator"
  spec.version = EmProduct::VERSION
  spec.authors = ["SmileintheSky"]
  spec.email = ["befruitful12@gmail.com"]

  spec.summary = "Product payload validation for EM pipelines (Ruby port of product-validator / em_product)."
  spec.description = "Validates standard and source product hashes: ISO dates, HTTPS URLs, GTIN/ISBN UPCs, " \
                       "specifications shape, category uniqueness, HTML constraints, dimensions, and nested variants."
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.0.0"

  spec.files = Dir["lib/**/*.rb", "README.md", "product_validator.gemspec"]
  spec.require_paths = ["lib"]

  spec.add_dependency "dry-validation", ">= 1.10", "< 2"

  spec.add_development_dependency "minitest", ">= 5"
end
