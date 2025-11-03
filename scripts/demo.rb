# frozen_string_literal: true

$LOAD_PATH.unshift File.expand_path('../lib', __dir__)

require 'catalogue'
require 'product'
require 'delivery_rules'
require 'offers/buy_n_get_m_percent_off_per_pair'
require 'basket'

catalogue = Catalogue.new(
  [
    Product.new('R01', 'Red Widget', '32.95'),
    Product.new('G01', 'Green Widget', '24.95'),
    Product.new('B01', 'Blue Widget', '7.95')
  ]
)
offers = [
  Offers::BuyNGetMPercentOffPerPair.new(code: 'R01', items_to_qualify: 2, discount_percent: 50)
]
rules = DeliveryRules.new(
  [
    DeliveryRules::Tier.new(max_subtotal: '50', fee: '4.95'),
    DeliveryRules::Tier.new(max_subtotal: '90', fee: '2.95'),
    DeliveryRules::Tier.new(max_subtotal: nil, fee: '0')
  ]
)

basket = Basket.new(
  catalogue: catalogue,
  delivery_rules: rules,
  offers: offers
)

# Use command line arguments or default values
product_codes = ARGV.empty? ? %w[B01 G01] : ARGV

puts "Adding products: #{product_codes.join(', ')}"
product_codes.each { |code| basket.add(code) }
puts "Total: $#{basket.total}"
