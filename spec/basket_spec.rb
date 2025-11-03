# frozen_string_literal: true

$LOAD_PATH.unshift File.expand_path('../lib', __dir__)

require 'product'
require 'catalogue'
require 'delivery_rules'
require 'offers/buy_n_get_m_percent_off_per_pair'
require 'basket'

RSpec.describe 'Basket pricing' do
  let(:catalogue) do
    Catalogue.new(
      [
        Product.new('R01', 'Red Widget', '32.95'),
        Product.new('G01', 'Green Widget', '24.95'),
        Product.new('B01', 'Blue Widget', '7.95')
      ]
    )
  end

  let(:offers) do
    [Offers::BuyNGetMPercentOffPerPair.new(code: 'R01', items_to_qualify: 2, discount_percent: 50)]
  end

  let(:rules) do
    DeliveryRules.new(
      [
        DeliveryRules::Tier.new(max_subtotal: '50', fee: '4.95'),
        DeliveryRules::Tier.new(max_subtotal: '90', fee: '2.95'),
        DeliveryRules::Tier.new(max_subtotal: nil, fee: '0')
      ]
    )
  end

  let(:basket) { Basket.new(catalogue: catalogue, delivery_rules: rules, offers: offers) }

  context 'when the basket is empty' do
    it 'returns 0 with delivery fee' do
      expect(basket.total).to eq('4.95')
    end
  end

  context 'when the basket has one item' do
    let(:items) { %w[B01] }

    before { items.each { |code| basket.add(code) } }

    it 'returns item price plus delivery fee' do
      expect(basket.total).to eq('12.90')
    end
  end

  context 'when testing provided examples' do
    context 'with B01, G01' do
      let(:items) { %w[B01 G01] }

      before { items.each { |code| basket.add(code) } }

      it 'returns 37.85' do
        expect(basket.total).to eq('37.85')
      end
    end

    context 'with R01, R01' do
      let(:items) { %w[R01 R01] }

      before { items.each { |code| basket.add(code) } }

      it 'returns 54.37 (with 50% off second R01)' do
        expect(basket.total).to eq('54.37')
      end
    end

    context 'with R01, G01' do
      let(:items) { %w[R01 G01] }

      before { items.each { |code| basket.add(code) } }

      it 'returns 60.85' do
        expect(basket.total).to eq('60.85')
      end
    end

    context 'with B01, B01, R01, R01, R01' do
      let(:items) { %w[B01 B01 R01 R01 R01] }

      before { items.each { |code| basket.add(code) } }

      it 'returns 98.27' do
        expect(basket.total).to eq('98.27')
      end
    end
  end
end
