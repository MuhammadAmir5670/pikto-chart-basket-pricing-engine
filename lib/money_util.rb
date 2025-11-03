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

  # Round amount to 2 decimal places for monetary precision
  def round(amount:, precision: 2)
    dec(amount).round(precision, BigDecimal::ROUND_DOWN)
  end

  # Format a BigDecimal amount as a currency string
  def format(amount)
    rounded = round(amount: amount, precision: 2)
    Kernel.format('%.2f', rounded)
  end

  def dec_or_nil(value)
    value.nil? ? nil : dec(value)
  end
end
