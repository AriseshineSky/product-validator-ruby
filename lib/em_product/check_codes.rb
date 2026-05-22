# frozen_string_literal: true

module EmProduct
  # Mirrors Python package `checkdigit` (`gs1` / `isbn`) for UPC/GTIN and ISBN validation.
  module CheckCodes
    module_function

    def cleanse(data)
      data.to_s.tr("-", "").delete(" ")
    end

    # Same semantics as `checkdigit.gs1.validate`.
    def gs1_validate(data)
      data = cleanse(data)
      return false if data.length < 2

      body = data[0..-2]
      expected = gs1_calculate_check_char(body)
      expected == data[-1]
    end

    def gs1_calculate_check_char(data_without_check)
      data = cleanse(data_without_check)
      reversed_digits = data.chars.reverse.map(&:to_i)
      weights = [3, 1] * ((reversed_digits.length / 2.0).ceil)
      total_sum = reversed_digits.each_with_index.sum do |digit, i|
        digit * weights[i]
      end
      convert_gs1_check(10 - (total_sum % 10))
    end

    def convert_gs1_check(digit)
      # Python `convert(digit, False)`: 10 -> "0", 11 -> "0"
      case digit
      when 10, 11 then "0"
      else digit.to_s
      end
    end

    # Same semantics as `checkdigit.isbn.validate`.
    def isbn_validate(data)
      data = cleanse(data)
      return false if data.length < 2

      expected = isbn_calculate_check_char(data[0..-2])
      return false if expected == "Invalid"

      expected == data[-1].upcase
    end

    def isbn_calculate_check_char(data_without_check)
      data = cleanse(data_without_check)
      if data.length == 9
        # ISBN-10 body
        total_sum = data.chars.each_with_index.sum do |digit, i|
          digit.to_i * (10 - i)
        end
        convert_isbn10_check(11 - (total_sum % 11))
      elsif data.length == 12
        # ISBN-13 body
        weights = [1, 3] * 6
        total_sum = data.chars.each_with_index.sum do |digit, i|
          digit.to_i * weights[i]
        end
        convert_gs1_check(10 - (total_sum % 10))
      else
        "Invalid"
      end
    end

    def convert_isbn10_check(digit)
      # Python `convert` default isbn10=True
      case digit
      when 10 then "X"
      when 11 then "0"
      else digit.to_s
      end
    end

    def valid_product_code?(raw)
      gs1_validate(raw) || isbn_validate(raw)
    end
  end
end
