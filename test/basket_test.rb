# frozen_string_literal: true

require "minitest/autorun"
require_relative "../lib/basket"

class BasketTest < Minitest::Test
  def setup
    @product_catalogue = {
      "R01" => "32.95",
      "G01" => "24.95",
      "B01" => "7.95"
    }

    @delivery_rules = DeliveryRules.new([
      DeliveryRule.new(maximum: "50.00", charge: "4.95"),
      DeliveryRule.new(maximum: "90.00", charge: "2.95"),
      DeliveryRule.new(maximum: nil, charge: "0.00")
    ])

    @offers = [BuyOneGetSecondHalfPriceOffer.new(product_code: "R01")]
  end

  def test_blue_and_green_widgets
    assert_equal 37.85, build_basket(%w[B01 G01]).total
  end

  def test_two_red_widgets
    assert_equal 54.37, build_basket(%w[R01 R01]).total
  end

  def test_red_and_green_widgets
    assert_equal 60.85, build_basket(%w[R01 G01]).total
  end

  def test_two_blue_widgets_and_three_red_widgets
    assert_equal 98.27, build_basket(%w[B01 B01 R01 R01 R01]).total
  end

  def test_add_returns_basket_to_allow_chaining
    basket = Basket.new(@product_catalogue, @delivery_rules, @offers)

    assert_same basket, basket.add("B01")
  end

  def test_unknown_product_code_raises_error
    basket = Basket.new(@product_catalogue, @delivery_rules, @offers)

    error = assert_raises(ArgumentError) { basket.add("X01") }
    assert_equal "Unknown product code: X01", error.message
  end

  private

  def build_basket(product_codes)
    Basket.new(@product_catalogue, @delivery_rules, @offers).tap do |basket|
      product_codes.each { |code| basket.add(code) }
    end
  end
end
