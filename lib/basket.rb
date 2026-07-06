# frozen_string_literal: true

require "bigdecimal"

# Basket calculates the total price for Acme Widget Co orders.
#
# It is initialised with:
# - a product catalogue, for example { "R01" => "32.95" }
# - delivery rules
# - offer objects
class Basket
  def initialize(product_catalogue, delivery_rules, offers = [])
    @product_catalogue = product_catalogue.transform_values { |price| decimal(price) }
    @delivery_rules = delivery_rules
    @offers = offers
    @items = []
  end

  def add(product_code)
    unless @product_catalogue.key?(product_code)
      raise ArgumentError, "Unknown product code: #{product_code}"
    end

    @items << product_code
    self
  end

  # Returns the basket total as a number with two decimal places.
  #
  # The assessment examples require totals like 54.37 and 98.27. Those values
  # are produced by truncating the final amount to two decimal places, not by
  # rounding half up.
  def total
    discounted_subtotal = subtotal_after_offers
    final_amount = discounted_subtotal + @delivery_rules.charge_for(discounted_subtotal)

    truncate_to_two_decimal_places(final_amount).to_f
  end

  def formatted_total
    format("$%.2f", total)
  end

  private

  def subtotal_before_offers
    @items.reduce(BigDecimal("0")) do |sum, product_code|
      sum + @product_catalogue.fetch(product_code)
    end
  end

  def subtotal_after_offers
    subtotal_before_offers - total_discount
  end

  def total_discount
    @offers.reduce(BigDecimal("0")) do |sum, offer|
      sum + offer.discount(@items, @product_catalogue)
    end
  end

  def truncate_to_two_decimal_places(amount)
    amount.round(2, BigDecimal::ROUND_DOWN)
  end

  def decimal(value)
    BigDecimal(value.to_s)
  end
end

# A collection of ordered delivery rules.
#
# Rules are checked in the order supplied, so put the lowest threshold first and
# a catch-all rule last.
class DeliveryRules
  def initialize(rules)
    @rules = rules
  end

  def charge_for(subtotal)
    rule = @rules.find { |candidate| candidate.applies_to?(subtotal) }
    raise ArgumentError, "No delivery rule matches subtotal #{subtotal.to_f}" unless rule

    rule.charge
  end
end

# One delivery rule.
#
# maximum means "applies when subtotal is under this amount".
# maximum: nil means the rule is a catch-all.
class DeliveryRule
  attr_reader :charge

  def initialize(maximum:, charge:)
    @maximum = maximum.nil? ? nil : BigDecimal(maximum.to_s)
    @charge = BigDecimal(charge.to_s)
  end

  def applies_to?(subtotal)
    @maximum.nil? || subtotal < @maximum
  end
end

# Offer: buy one item with the configured product code and get the second half
# price. It applies once per pair, so 4 red widgets receive 2 half-price widgets.
class BuyOneGetSecondHalfPriceOffer
  def initialize(product_code:)
    @product_code = product_code
  end

  def discount(items, product_catalogue)
    pairs = items.count(@product_code) / 2
    product_price = product_catalogue.fetch(@product_code)

    product_price * BigDecimal("0.5") * pairs
  end
end
