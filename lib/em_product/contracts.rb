# frozen_string_literal: true

require "dry-validation"

module EmProduct
  # dry-validation contracts for product payloads: aggregated errors and stable messages.
  module Contracts
    module_function

    def flatten_message_tree(tree, prefix = [])
      case tree
      when Hash
        tree.each_with_object({}) do |(key, child), acc|
          path = prefix + [key]
          acc.merge!(flatten_message_tree(child, path))
        end
      when Array
        { prefix.join(".").to_sym => tree }
      else
        { prefix.join(".").to_sym => Array(tree) }
      end
    end

    def failure_result(result)
      flat = flatten_message_tree(result.errors.to_h)
      ValidationError.new(flat)
    end

    class VariantContract < Dry::Validation::Contract
      params do
        required(:sku).filled(:string)
        required(:price).filled
        optional(:currency).maybe(:string)
        optional(:available_qty).maybe(:integer)
        optional(:barcode)
        optional(:variant_id)
        optional(:images).maybe(:string)
        required(:option_values).array(:hash) do
          required(:option_name).filled(:string)
          required(:option_value).filled(:string)
          optional(:option_id).maybe(:string)
          optional(:option_value_id).maybe(:string)
        end
      end

      rule(:images) do
        next if values[:images].nil?

        begin
          Validators.images_semicolon_http!(values[:images])
        rescue ValidationError => e
          e.errors[:images].each { |msg| key(:images).failure(msg) }
        end
      end
    end

    class StandardProductContract < Dry::Validation::Contract
      params do
        required(:sku).filled
        required(:price).filled
        optional(:currency).maybe(:string)
        optional(:available_qty)
        required(:date).filled
        required(:url).filled
        required(:source).filled
        required(:images).filled
        required(:product_id).filled
        required(:existence).filled
        required(:title).filled
        required(:description).filled
        required(:shipping_fee).filled
        optional(:title_en).maybe(:string)
        optional(:description_en).maybe(:string)
        optional(:summary).maybe(:string)
        optional(:brand).maybe(:string)
        optional(:videos)
        optional(:returnable)
        optional(:reviews)
        optional(:rating)
        optional(:sold_count)
        optional(:shipping_days_min)
        optional(:shipping_days_max)
        optional(:width)
        optional(:height)
        optional(:upc).maybe(:string)
        optional(:specifications)
        optional(:categories).maybe(:string)
        optional(:weight)
        optional(:length)
        optional(:has_only_default_variant)
        optional(:options).maybe do
          array(:hash) do
            required(:name).filled(:string)
            optional(:id)
          end
        end
        optional(:variants).maybe(:array)
      end

      rule(:date) do
        begin
          Validators.standard_date!(values[:date])
        rescue ValidationError => e
          e.errors[:date].each { |msg| key(:date).failure(msg) }
        end
      end

      rule(:url) do
        begin
          Validators.url_https!(values[:url])
        rescue ValidationError => e
          e.errors[:url].each { |msg| key(:url).failure(msg) }
        end
      end

      rule(:images) do
        begin
          Validators.images_semicolon_http!(values[:images])
        rescue ValidationError => e
          e.errors[:images].each { |msg| key(:images).failure(msg) }
        end
      end

      rule(:description) do
        begin
          Validators.description_standard!(values[:description])
        rescue ValidationError => e
          e.errors[:description].each { |msg| key(:description).failure(msg) }
        end
      end

      rule(:specifications) do
        begin
          Validators.specifications!(values[:specifications])
        rescue ValidationError => e
          e.errors[:specifications].each { |msg| key(:specifications).failure(msg) }
        end
      end

      rule(:categories) do
        begin
          Validators.categories_unique!(values[:categories])
        rescue ValidationError => e
          e.errors[:categories].each { |msg| key(:categories).failure(msg) }
        end
      end

      rule(:weight) do
        begin
          Validators.weight_cap!(values[:weight])
        rescue ValidationError => e
          e.errors[:weight].each { |msg| key(:weight).failure(msg) }
        end
      end

      rule(:length) do
        begin
          Validators.length_cap!(values[:length])
        rescue ValidationError => e
          e.errors[:length].each { |msg| key(:length).failure(msg) }
        end
      end
    end

    class SourceProductContract < Dry::Validation::Contract
      params do
        required(:sku).filled
        required(:price).filled
        optional(:currency).maybe(:string)
        optional(:available_qty)
        required(:date).filled
        required(:url).filled
        required(:images).filled
        required(:product_id).filled
        required(:existence).filled
        required(:title).filled
        optional(:description).maybe(:string)
        required(:shipping_fee).filled
        optional(:summary).maybe(:string)
        optional(:brand).maybe(:string)
        optional(:videos)
        optional(:returnable)
        optional(:reviews)
        optional(:rating)
        optional(:sold_count)
        optional(:shipping_days_min)
        optional(:shipping_days_max)
        optional(:width)
        optional(:height)
        optional(:upc).maybe(:string)
        optional(:specifications)
        optional(:categories).maybe(:string)
        optional(:weight)
        optional(:length)
        optional(:has_only_default_variant)
        optional(:options).maybe do
          array(:hash) do
            required(:name).filled(:string)
            optional(:id)
          end
        end
        optional(:variants).maybe(:array)
      end

      rule(:date) do
        begin
          Validators.source_date!(values[:date])
        rescue ValidationError => e
          e.errors[:date].each { |msg| key(:date).failure(msg) }
        end
      end

      rule(:url) do
        begin
          Validators.url_https!(values[:url])
        rescue ValidationError => e
          e.errors[:url].each { |msg| key(:url).failure(msg) }
        end
      end

      rule(:images) do
        begin
          Validators.images_semicolon_http!(values[:images])
        rescue ValidationError => e
          e.errors[:images].each { |msg| key(:images).failure(msg) }
        end
      end

      rule(:description) do
        next if values[:description].nil?

        begin
          Validators.description_source!(values[:description])
        rescue ValidationError => e
          e.errors[:description].each { |msg| key(:description).failure(msg) }
        end
      end

      rule(:specifications) do
        begin
          Validators.specifications!(values[:specifications])
        rescue ValidationError => e
          e.errors[:specifications].each { |msg| key(:specifications).failure(msg) }
        end
      end

      rule(:categories) do
        begin
          Validators.categories_unique!(values[:categories])
        rescue ValidationError => e
          e.errors[:categories].each { |msg| key(:categories).failure(msg) }
        end
      end

      rule(:weight) do
        begin
          Validators.weight_cap!(values[:weight])
        rescue ValidationError => e
          e.errors[:weight].each { |msg| key(:weight).failure(msg) }
        end
      end

      rule(:length) do
        begin
          Validators.length_cap!(values[:length])
        rescue ValidationError => e
          e.errors[:length].each { |msg| key(:length).failure(msg) }
        end
      end
    end
  end
end
