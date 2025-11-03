# frozen_string_literal: true

require_relative 'money_util'

class Basket
  def initialize(catalogue:, delivery_rules:, offers: [])
    @catalogue = catalogue
    @delivery_rules = delivery_rules
    @offers = offers
    @items = Hash.new(0)
  end

  def add(code)
    @catalogue.fetch(code)
    @items[code] += 1
  end

  # Calculate total as BigDecimal for further operations
  def total_decimal
    line_items = build_line_items
    merchandise_subtotal = line_items.sum { |_code, h| h[:unit_price] * h[:qty] }

    total_discount = @offers.sum { |offer| offer.discount_for(line_items) }

    discounted_subtotal = merchandise_subtotal - total_discount
    delivery_fee = @delivery_rules.fee_for(discounted_subtotal)

    MoneyUtil.round(amount: discounted_subtotal + delivery_fee)
  end

  # Format total as string for display (backwards compatible)
  def total
    MoneyUtil.format(total_decimal)
  end

  private

  def build_line_items
    @items.each_with_object({}) do |(code, qty), acc|
      product = @catalogue.fetch(code)
      acc[code] = { qty: qty, unit_price: product.price }
    end
  end
end
