# frozen_string_literal: true

require 'bigdecimal'
require 'bigdecimal/util'

module MoneyUtil
  module_function

  def dec(value)
    case value
    when BigDecimal then value
    when String     then BigDecimal(value)
    when Numeric    then value.to_d
    else
      raise ArgumentError, "Unsupported money value: #{value.inspect}"
    end
  end

  def format(amount)
    # Round down to 2 decimals and return as string with two digits
    amount = dec(amount).round(2, BigDecimal::ROUND_DOWN)
    Kernel.format('%.2f', amount)
  end

  def dec_or_nil(value)
    value.nil? ? nil : dec(value)
  end
end
