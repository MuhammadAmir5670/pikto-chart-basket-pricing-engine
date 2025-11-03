# frozen_string_literal: true

class Catalogue
  def initialize(products)
    @by_code = products.to_h { |p| [p.code, p] }
  end

  def fetch(code)
    @by_code.fetch(code) { raise ArgumentError, "Unknown product code: #{code}" }
  end
end
