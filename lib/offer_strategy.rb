# frozen_string_literal: true

# Interface for offer strategies. Implement #discount_for(line_items)
# where line_items is a hash: { "CODE" => { qty: Integer, unit_price: BigDecimal } }
class OfferStrategy
  def discount_for(_line_items)
    raise NotImplementedError
  end
end
