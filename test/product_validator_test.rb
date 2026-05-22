# frozen_string_literal: true

require "minitest/autorun"
require_relative "../lib/product_validator"

class ProductValidatorTest < Minitest::Test
  def setup
    @product_data = {
      sku: "SKU123",
      price: 10.0,
      available_qty: 5,
      date: "2024-09-06T10:35:27",
      url: "https://example.com/product",
      source: "example_source",
      images: "https://example.com/image.jpg;https://example.com/image2.jpg",
      product_id: "12345",
      existence: true,
      title: "Test Product",
      title_en: "Test Product EN",
      description: "This is a test product",
      description_en: "This is an English description",
      summary: "A short summary",
      upc: "123456789012",
      brand: "TestBrand",
      specifications: [{ "name" => "Color", "value" => "Red" }],
      categories: "Category1>Category2",
      videos: "https://example.com/video.mp4",
      options: [{ name: "Color", id: "color_1" }],
      variants: [
        {
          images: "https://example.com/image.jpg;https://example.com/image2.jpg",
          sku: "VARIANT123",
          barcode: "VARIANT123",
          variant_id: "VARIANT123",
          price: 12.5,
          available_qty: 10,
          option_values: [
            {
              option_id: "1",
              option_value_id: "10",
              option_name: "Size",
              option_value: "Medium"
            }
          ]
        }
      ],
      returnable: true,
      reviews: 100,
      rating: 4.5,
      sold_count: 50,
      shipping_fee: 5.0,
      shipping_days_min: 2,
      shipping_days_max: 5,
      weight: 1.2,
      width: 10.0,
      height: 20.0,
      length: 10.0,
      has_only_default_variant: false,
      currency: "USD"
    }
  end

  def test_standard_product_valid_data
    EmProduct::StandardProduct.new(@product_data)
  end

  def test_remove_invalid_upc
    data = @product_data.merge(upc: "97673485")
    product = EmProduct::StandardProduct.new(data)
    assert_nil product.upc
  end

  def test_unique_category
    data = @product_data.merge(categories: "Category1 > Category1")
    err = assert_raises(EmProduct::ValidationError) do
      EmProduct::StandardProduct.new(data)
    end
    assert_includes err.message, "category must be unique"
  end

  def test_weight_over_limit_raises_error
    data = @product_data.merge(weight: 2.6)
    err = assert_raises(EmProduct::ValidationError) do
      EmProduct::StandardProduct.new(data)
    end
    assert_includes err.message, "weight must be less than or equal to 2.5lb"
  end

  def test_length_over_limit_raises_error
    data = @product_data.merge(length: 12.1)
    err = assert_raises(EmProduct::ValidationError) do
      EmProduct::StandardProduct.new(data)
    end
    assert_includes err.message, "length must be less than or equal to 12 inches"
  end
end
