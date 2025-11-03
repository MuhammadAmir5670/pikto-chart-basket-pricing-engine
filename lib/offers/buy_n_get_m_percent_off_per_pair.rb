# frozen_string_literal: true

require_relative '../offer_strategy'
require_relative '../money_util'

module Offers
  # Strategy: Buy X items and get Y% off one item per qualifying group.
  # Example: Buy 2, get the 2nd at 50% off -> items_to_qualify: 2, discount_percent: 50
  class BuyNGetMPercentOffPerPair < OfferStrategy
    attr_reader :code, :items_to_qualify, :discount_percent

    def initialize(code:, items_to_qualify:, discount_percent:)
      @code = code
      @items_to_qualify = Integer(items_to_qualify)
      @discount_percent = MoneyUtil.dec(discount_percent) # e.g., 50 means 50%
    end

    def discount_for(line_items)
      item = line_items[@code]
      return MoneyUtil.dec(0) unless item

      qty, unit_price = item.values_at(:qty, :unit_price)
      return MoneyUtil.dec(0) if qty < @items_to_qualify

      qualifying_groups = qty / @items_to_qualify
      discount_per_group = unit_price * discount_rate
      total_discount = discount_per_group * qualifying_groups

      # Round discount to cents for retail accuracy
      total_discount.round(2, BigDecimal::ROUND_HALF_EVEN)
    end

    private

    def discount_rate
      @discount_percent / 100
    end
  end
end
