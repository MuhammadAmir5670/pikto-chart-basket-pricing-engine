# frozen_string_literal: true

require_relative 'money_util'

class Product
  attr_reader :code, :name, :price

  def initialize(code, name, price)
    @code  = code
    @name  = name
    @price = MoneyUtil.dec(price)
  end
end
