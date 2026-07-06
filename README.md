# Acme Widget Co Basket

Ruby solution for the Acme Widget Co shopping basket technical assessment.

The basket supports:

- a product catalogue
- delivery charge rules
- special offers
- adding products by product code
- calculating the final basket total

## Product catalogue

| Product | Code | Price |
|---|---:|---:|
| Red Widget | `R01` | `$32.95` |
| Green Widget | `G01` | `$24.95` |
| Blue Widget | `B01` | `$7.95` |

## Delivery rules

Delivery is calculated from the discounted basket subtotal.

| Discounted subtotal | Delivery charge |
|---:|---:|
| Under `$50` | `$4.95` |
| `$50` to under `$90` | `$2.95` |
| `$90` or more | Free |

## Offer rules

The included offer is:

> Buy one red widget, get the second red widget half price.

This offer is applied once per pair of red widgets. For example:

- 2 red widgets receive 1 half-price red widget
- 3 red widgets receive 1 half-price red widget
- 4 red widgets receive 2 half-price red widgets

## Requirements

Ruby 3.x is recommended. The code only uses Ruby's standard library, so no gems need to be installed.

## How to run the examples

From the project root:

```bash
ruby example.rb
```

Expected output:

```text
B01, G01 => $37.85
R01, R01 => $54.37
R01, G01 => $60.85
B01, B01, R01, R01, R01 => $98.27
```

## How to run the tests

From the project root:

```bash
ruby test/basket_test.rb
```

Expected result:

```text
6 runs, 6 assertions, 0 failures, 0 errors, 0 skips
```

## Usage

```ruby
require_relative "lib/basket"

products = {
  "R01" => "32.95",
  "G01" => "24.95",
  "B01" => "7.95"
}

delivery_rules = DeliveryRules.new([
  DeliveryRule.new(maximum: "50.00", charge: "4.95"),
  DeliveryRule.new(maximum: "90.00", charge: "2.95"),
  DeliveryRule.new(maximum: nil, charge: "0.00")
])

offers = [BuyOneGetSecondHalfPriceOffer.new(product_code: "R01")]

basket = Basket.new(products, delivery_rules, offers)
basket.add("R01")
basket.add("G01")

basket.total           # => 60.85
basket.formatted_total # => "$60.85"
```

## Design notes

The main classes are:

- `Basket` - stores added product codes and calculates the final total.
- `DeliveryRules` - finds the correct delivery charge for a subtotal.
- `DeliveryRule` - represents one delivery tier.
- `BuyOneGetSecondHalfPriceOffer` - calculates the red-widget discount.

Prices are handled with `BigDecimal` internally to avoid floating-point calculation issues.

## Assumptions

- `Basket#total` returns a numeric value, for example `37.85`.
- `Basket#formatted_total` returns a display string, for example `"$37.85"`.
- Delivery is calculated after offers have been applied.
- Delivery thresholds are exclusive upper limits: under `$50`, under `$90`, and `$90` or more.
- The final amount is truncated to two decimal places because the provided examples require `$54.37` and `$98.27` rather than rounded-up values.
- Invalid product codes raise an `ArgumentError`.
