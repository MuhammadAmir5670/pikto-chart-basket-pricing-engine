# frozen_string_literal: true

require_relative 'money_util'

class DeliveryRules
  Tier = Struct.new(:max_subtotal, :fee, keyword_init: true) do
    def initialize(max_subtotal:, fee:)
      super(max_subtotal: MoneyUtil.dec_or_nil(max_subtotal), fee: MoneyUtil.dec(fee))
    end
  end

  def initialize(tiers)
    @tiers = tiers
  end

  # Calculate delivery fee based on post-discount merchandise subtotal.
  def fee_for(subtotal)
    s = MoneyUtil.dec(subtotal)
    tier = @tiers.find { |t| t.max_subtotal.nil? || s < t.max_subtotal }
    tier ? tier.fee : MoneyUtil.dec(0)
  end
end
