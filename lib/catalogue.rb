# frozen_string_literal: true

class Catalogue
  def initialize(products)
    @products = products.to_h { |p| [p.code, p] }
  end

  def fetch(code)
    @products.fetch(code) { raise ArgumentError, "Unknown product code: #{code}" }
  end
end
