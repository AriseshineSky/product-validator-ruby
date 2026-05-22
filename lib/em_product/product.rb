# frozen_string_literal: true

require "time"
require_relative "check_codes"

module EmProduct
  class ValidationError < StandardError
    attr_reader :errors

    def initialize(errors)
      @errors = errors.transform_values { |v| Array(v) }.freeze
      super(@errors.map { |field, msgs| "#{field}: #{msgs.join(', ')}" }.join("; "))
    end
  end

  module_function

  def deep_symbolize_keys(obj)
    case obj
    when Hash
      obj.transform_keys { |k| k.is_a?(Symbol) ? k : k.to_sym }
          .transform_values { |v| deep_symbolize_keys(v) }
    when Array
      obj.map { deep_symbolize_keys(_1) }
    else
      obj
    end
  end

  class OptionValue
    attr_reader :option_id, :option_value_id, :option_name, :option_value

    def initialize(option_name:, option_value:, option_id: nil, option_value_id: nil)
      @option_id = option_id
      @option_value_id = option_value_id
      @option_name = option_name
      @option_value = option_value
    end

    def self.from_hash(h)
      h = EmProduct.deep_symbolize_keys(h)
      new(
        option_id: h[:option_id],
        option_value_id: h[:option_value_id],
        option_name: h.fetch(:option_name),
        option_value: h.fetch(:option_value)
      )
    end
  end

  class OptionDict
    attr_reader :name, :id

    def initialize(name:, id: nil)
      @name = name
      @id = id
    end

    def self.from_hash(h)
      h = EmProduct.deep_symbolize_keys(h)
      new(name: h.fetch(:name), id: h[:id])
    end
  end

  class Variant
    attr_reader :sku, :price, :currency, :available_qty
    attr_reader :barcode, :variant_id, :option_values, :images

    def initialize(
      sku:, price:,
      option_values:,
      barcode: nil, variant_id: nil, images: nil,
      currency: "USD", available_qty: nil
    )
      @sku = sku
      @price = price
      @currency = currency.nil? ? "USD" : currency
      @available_qty = available_qty
      @barcode = barcode
      @variant_id = variant_id
      @option_values = option_values
      @images = images
    end

    def self.from_hash(h)
      h = EmProduct.deep_symbolize_keys(h)
      result = Contracts::VariantContract.new.call(h)
      raise Contracts.failure_result(result) if result.failure?

      ovs = Array(h[:option_values]).map { OptionValue.from_hash(_1) }
      new(
        sku: h.fetch(:sku),
        price: h.fetch(:price),
        currency: h.fetch(:currency, "USD"),
        available_qty: h[:available_qty],
        barcode: h[:barcode],
        variant_id: h[:variant_id],
        option_values: ovs,
        images: h[:images]
      )
    end
  end

  # Loose record shape (Python `ProductSource`): types are not strictly enforced beyond structure.
  class ProductSource
    attr_reader :attributes

    def initialize(raw)
      @attributes = EmProduct.deep_symbolize_keys(raw)
    end
  end

  class StandardProduct
    attr_reader(*%i[
      sku price currency available_qty
      date url source images product_id existence
      title title_en description description_en summary
      upc brand specifications categories videos
      options variants
      returnable reviews rating sold_count
      shipping_fee shipping_days_min shipping_days_max
      weight width height length
      has_only_default_variant
    ])

    def initialize(raw)
      h = EmProduct.deep_symbolize_keys(raw)
      result = Contracts::StandardProductContract.new.call(h)
      raise Contracts.failure_result(result) if result.failure?

      @currency = h.key?(:currency) ? h[:currency] : "USD"
      @sku = h.fetch(:sku)
      @price = h.fetch(:price)
      @available_qty = h[:available_qty]
      @date = Validators.standard_date!(h.fetch(:date))
      @url = Validators.url_https!(h.fetch(:url))
      @source = h.fetch(:source)
      @images = Validators.images_semicolon_http!(h.fetch(:images))
      @product_id = h.fetch(:product_id)
      @existence = h.fetch(:existence)
      @title = h.fetch(:title)
      @title_en = h[:title_en]
      @description = Validators.description_standard!(h.fetch(:description))
      @description_en = h[:description_en]
      @summary = h[:summary]
      @upc = Validators.normalize_upc(h[:upc])
      @brand = h[:brand]
      @specifications = Validators.specifications!(h[:specifications])
      @categories = Validators.categories_unique!(h[:categories])
      @videos = h[:videos]
      @options = self.class.map_option_dicts(h[:options])
      @variants = self.class.map_variants(h[:variants])
      @returnable = h[:returnable]
      @reviews = h[:reviews]
      @rating = h[:rating]
      @sold_count = h[:sold_count]
      @shipping_fee = h.fetch(:shipping_fee)
      @shipping_days_min = h[:shipping_days_min]
      @shipping_days_max = h[:shipping_days_max]
      @weight = Validators.weight_cap!(h[:weight])
      @width = h[:width]
      @height = h[:height]
      @length = Validators.length_cap!(h[:length])
      @has_only_default_variant = h[:has_only_default_variant]
    end

    def self.map_option_dicts(list)
      return nil if list.nil?

      Array(list).map { OptionDict.from_hash(_1) }
    end

    def self.map_variants(list)
      return nil if list.nil?

      Array(list).map { |item| Variant.from_hash(item) }
    end
  end

  class SourceProduct
    attr_reader(*%i[
      sku price currency available_qty
      date url images product_id existence
      title description summary
      upc brand specifications categories videos
      options variants
      returnable reviews rating sold_count
      shipping_fee shipping_days_min shipping_days_max
      weight width height length
      has_only_default_variant
    ])

    def initialize(raw)
      h = EmProduct.deep_symbolize_keys(raw)
      result = Contracts::SourceProductContract.new.call(h)
      raise Contracts.failure_result(result) if result.failure?

      @currency = h.key?(:currency) ? h[:currency] : "USD"
      @sku = h.fetch(:sku)
      @price = h.fetch(:price)
      @available_qty = h[:available_qty]
      @date = Validators.source_date!(h.fetch(:date))
      @url = Validators.url_https!(h.fetch(:url))
      @images = Validators.images_semicolon_http!(h.fetch(:images))
      @product_id = h.fetch(:product_id)
      @existence = h.fetch(:existence)
      @title = h.fetch(:title)
      @description = Validators.description_source!(h[:description])
      @summary = h[:summary]
      @upc = Validators.normalize_upc(h[:upc])
      @brand = h[:brand]
      @specifications = Validators.specifications!(h[:specifications])
      @categories = Validators.categories_unique!(h[:categories])
      @videos = h[:videos]
      @options = StandardProduct.map_option_dicts(h[:options])
      @variants = StandardProduct.map_variants(h[:variants])
      @returnable = h[:returnable]
      @reviews = h[:reviews]
      @rating = h[:rating]
      @sold_count = h[:sold_count]
      @shipping_fee = h.fetch(:shipping_fee)
      @shipping_days_min = h[:shipping_days_min]
      @shipping_days_max = h[:shipping_days_max]
      @weight = Validators.weight_cap!(h[:weight])
      @width = h[:width]
      @height = h[:height]
      @length = h[:length]
      @has_only_default_variant = h[:has_only_default_variant]
    end
  end

  # Shared validation helpers aligned with `em_product.product` (Pydantic) behavior.
  module Validators
    module_function

    A_TAG = /<a\s+[^>]*>/i

    def standard_date!(value)
      time = Time.iso8601(value.to_s)
      time.strftime("%Y-%m-%dT%H:%M:%S")
    rescue ArgumentError
      raise ValidationError.new(date: ["date must be in ISO 8601 format and omit microseconds"])
    end

    def source_date!(value)
      case value
      when Time
        value
      else
        Time.iso8601(value.to_s)
      end
    rescue ArgumentError
      raise ValidationError.new(date: ["invalid date"])
    end

    def url_https!(url)
      return url if url.nil?

      unless url.to_s.start_with?("https")
        raise ValidationError.new(url: ["url must be a string and startswith http"])
      end

      url
    end

    def images_semicolon_http!(images)
      unless images.is_a?(String)
        raise ValidationError.new(images: ["images must be a string"])
      end

      images.split(";").each do |image|
        unless image.start_with?("http")
          raise ValidationError.new(images: ["images must be a string"])
        end
      end

      images
    end

    def normalize_upc(upc)
      return nil if upc.nil?

      CheckCodes.valid_product_code?(upc) ? upc : nil
    end

    def specifications!(specs)
      return nil if specs.nil?

      unless specs.is_a?(Array)
        raise ValidationError.new(
          specifications: [
            "1. Specifications must be None or List.\n2. specification must be like {name:name, value:value}"
          ]
        )
      end

      specs.each do |spec|
        unless spec.is_a?(Hash)
          raise ValidationError.new(
            specifications: [
              "1. Specifications must be None or List.\n2. specification must be like {name:name, value:value}"
            ]
          )
        end

        sh = EmProduct.deep_symbolize_keys(spec)
        rest = sh.except(:name, :value)
        unless rest.empty?
          raise ValidationError.new(
            specifications: [
              "1. Specifications must be None or List.\n2. specification must be like {name:name, value:value}"
            ]
          )
        end
        unless sh.key?(:name) && sh.key?(:value)
          raise ValidationError.new(
            specifications: [
              "1. Specifications must be None or List.\n2. specification must be like {name:name, value:value}"
            ]
          )
        end
      end

      specs
    end

    def categories_unique!(categories)
      return nil if categories.nil?

      seen = {}
      categories.to_s.split(">").each do |segment|
        label = segment.strip
        if seen.key?(label)
          raise ValidationError.new(categories: ["category must be unique"])
        end

        seen[label] = true
      end

      categories
    end

    def description_standard!(description)
      if description.nil? || description.to_s.strip.empty?
        raise ValidationError.new(description: ["Description can not be empty"])
      end

      if A_TAG.match?(description.to_s)
        raise ValidationError.new(description: ["There should be no a tag in description"])
      end

      description
    end

    def description_source!(description)
      return nil if description.nil?

      if A_TAG.match?(description.to_s)
        raise ValidationError.new(description: ["There should be no a tag in description"])
      end

      description
    end

    def weight_cap!(weight)
      return nil if weight.nil?

      w = Float(weight)
      if w > 2.5
        raise ValidationError.new(weight: ["weight must be less than or equal to 2.5lb"])
      end

      w
    end

    def length_cap!(length)
      return nil if length.nil?

      len = Float(length)
      if len > 12
        raise ValidationError.new(length: ["length must be less than or equal to 12 inches"])
      end

      len
    end
  end
end

require_relative "contracts"
