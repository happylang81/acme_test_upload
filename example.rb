# frozen_string_literal: true

require_relative "lib/basket"

PRODUCT_CATALOGUE = {
  "R01" => "32.95",
  "G01" => "24.95",
  "B01" => "7.95"
}.freeze

DELIVERY_RULES = DeliveryRules.new([
  DeliveryRule.new(maximum: "50.00", charge: "4.95"),
  DeliveryRule.new(maximum: "90.00", charge: "2.95"),
  DeliveryRule.new(maximum: nil, charge: "0.00")
])

OFFERS = [BuyOneGetSecondHalfPriceOffer.new(product_code: "R01")].freeze

examples = [
  %w[B01 G01],
  %w[R01 R01],
  %w[R01 G01],
  %w[B01 B01 R01 R01 R01]
]

examples.each do |product_codes|
  basket = Basket.new(PRODUCT_CATALOGUE, DELIVERY_RULES, OFFERS)
  product_codes.each { |code| basket.add(code) }

  puts "#{product_codes.join(', ')} => #{basket.formatted_total}"
end
