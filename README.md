# product_validator（Ruby）

与 Python 项目 `product-validator`（仓库内 `src/em_product`）中 `em_product` 模块**同一套数据格式规则**的 Ruby 实现，用于在入库/同步前校验商品 JSON（或 Hash）结构。

## 安装

在 Gemfile 中：

```ruby
gem "product_validator", path: "/path/to/product-validator-ruby"
# 或发布到 rubygems.org 后：
# gem "product_validator", "~> 0.1"
```

或本地构建安装：

```bash
gem build product_validator.gemspec
gem install product_validator-0.1.0.gem
```

要求 Ruby **≥ 3.0**（使用 `Hash#except` 等 API）。

## 使用

入口等价于 Python 的 `em_product`：可使用 `require "product_validator"` 或 `require "em_product"`。

```ruby
require "product_validator"

data = {
  sku: "SKU1",
  price: 9.99,
  date: "2024-09-06T10:35:27",
  url: "https://example.com/p/1",
  source: "shop",
  images: "https://cdn.example.com/a.jpg;https://cdn.example.com/b.jpg",
  product_id: "99",
  existence: true,
  title: "Widget",
  description: "A fine widget",
  shipping_fee: 0.0,
  weight: 1.0,
  length: 8.0
}

product = EmProduct::StandardProduct.new(data)
product.date   # => "2024-09-06T10:35:27"（去掉毫秒，与 Python 一致）
product.upc    # 非法条码会被规范为 nil（与 Python 一致）
```

校验失败时抛出 `EmProduct::ValidationError`，`#errors` 为字段到错误信息的映射（值为字符串数组）：

```ruby
begin
  EmProduct::StandardProduct.new(data)
rescue EmProduct::ValidationError => e
  e.errors # => { :weight => ["weight must be less than or equal to 2.5lb"], ... }
  e.message
end
```

### `SourceProduct`

与 Python 中 `SourceProduct` 对应：`description` 可为空；`date` 可为 `Time` 或可 `Time.iso8601` 解析的字符串；**不包含** `StandardProduct` 对 `length` 的上限校验（与上游 Pydantic 模型一致）。

```ruby
EmProduct::SourceProduct.new(
  data.merge(date: Time.now.utc, description: nil)
)
```

### 嵌套模型

- `EmProduct::Variant`、`EmProduct::OptionValue`、`EmProduct::OptionDict`：通过 `StandardProduct` / `SourceProduct` 的 `variants`、`options` 自动解析。
- `EmProduct::ProductSource`：仅做键规范化存储，不做字段级校验（与 Python 中未加校验的 `ProductSource` 一致）。

### 条码校验（`EmProduct::CheckCodes`）

与 Python 依赖的 [`checkdigit`](https://pypi.org/project/checkdigit/) 中 `gs1.validate` / `isbn.validate` 行为对齐，用于 `upc` 字段：

- `gs1_validate`：GTIN-8/12/13/14 等 GS1 校验位。
- `isbn_validate`：ISBN-10 / ISBN-13。

商品字段里若两者皆不通过，则 `upc` 置为 `nil`（不抛错）。

## 规则摘要（与 Python 对齐）

| 字段 / 区域 | 规则 |
|-------------|------|
| `date`（Standard） | ISO 8601，解析后格式化为无毫秒的 `YYYY-MM-DDTHH:MM:SS` |
| `url` | 必须以 `https` 开头 |
| `images` | 分号分隔；每一段须以 `http` 开头（含 `https`） |
| `specifications` | `nil` 或数组；每项为仅含 `name`、`value` 的 Hash |
| `categories` | `>` 分段；去首尾空格后各段不可重复 |
| `description`（Standard） | 非空；不允许出现带属性的 HTML `<a ...>` |
| `description`（Source） | 可为空；若存在则同样禁止上述 `<a ...>` |
| `upc` | GS1 或 ISBN 校验通过则保留，否则 `nil` |
| `weight` | 若有值，须 ≤ 2.5（磅，与 Python 文案一致） |
| `length`（仅 Standard） | 若有值，须 ≤ 12（英寸） |
| Variant `images` | 可选；若存在则与顶层 `images` 相同规则 |

## 开发与测试

```bash
cd product-validator-ruby
ruby -Ilib:test test/product_validator_test.rb
```

测试用例与 Python `tests/test_product.py` 中的场景对应（合法数据、非法 UPC 清空、分类重复、超重、超长）。

## 许可证

MIT（与 `product_validator.gemspec` 中声明一致）。
