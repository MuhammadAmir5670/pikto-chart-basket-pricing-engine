# frozen_string_literal: true

$LOAD_PATH.unshift File.expand_path('../../lib', __dir__)

require 'offers/buy_n_get_m_percent_off_per_pair'
require 'product'

RSpec.describe Offers::BuyNGetMPercentOffPerPair do
  let(:offer) { described_class.new(code: 'R01', items_to_qualify: 2, discount_percent: 50) }

  describe '#initialize' do
    it 'sets the product code' do
      expect(offer.code).to eq('R01')
    end

    it 'sets items_to_qualify as integer' do
      expect(offer.items_to_qualify).to eq(2)
      expect(offer.items_to_qualify).to be_an(Integer)
    end

    it 'sets discount_percent as BigDecimal' do
      expect(offer.discount_percent).to eq(BigDecimal('50'))
      expect(offer.discount_percent).to be_a(BigDecimal)
    end
  end

  describe '#discount_for' do
    let(:unit_price) { BigDecimal('32.95') }

    context 'when product is not in line items' do
      it 'returns zero discount' do
        line_items = {
          'G01' => { qty: 2, unit_price: BigDecimal('24.95') }
        }
        expect(offer.discount_for(line_items)).to eq(BigDecimal('0'))
      end
    end

    context 'when quantity is less than items_to_qualify' do
      it 'returns zero discount' do
        line_items = {
          'R01' => { qty: 1, unit_price: unit_price }
        }
        expect(offer.discount_for(line_items)).to eq(BigDecimal('0'))
      end
    end

    context 'when quantity exactly equals items_to_qualify' do
      it 'applies discount to one qualifying group' do
        line_items = {
          'R01' => { qty: 2, unit_price: unit_price }
        }
        # 50% of 32.95 = 16.475, rounded to 16.48
        discount = offer.discount_for(line_items)
        expect(discount).to eq(BigDecimal('16.48'))
      end
    end

    context 'when quantity is multiple of items_to_qualify' do
      it 'applies discount to each qualifying group' do
        line_items = {
          'R01' => { qty: 4, unit_price: unit_price }
        }
        # 2 groups * (50% of 32.95) = 2 * 16.475 = 32.95
        discount = offer.discount_for(line_items)
        expect(discount).to eq(BigDecimal('32.95'))
      end
    end

    context 'when quantity has remainder' do
      it 'only discounts complete groups' do
        line_items = {
          'R01' => { qty: 3, unit_price: unit_price }
        }
        # 1 complete group * (50% of 32.95) = 16.475, rounded to 16.48
        discount = offer.discount_for(line_items)
        expect(discount).to eq(BigDecimal('16.48'))
      end

      it 'handles 5 items (2 complete groups)' do
        line_items = {
          'R01' => { qty: 5, unit_price: unit_price }
        }
        # 2 groups * (50% of 32.95) = 32.95
        discount = offer.discount_for(line_items)
        expect(discount).to eq(BigDecimal('32.95'))
      end
    end

    context 'with different discount percentages' do
      it 'handles 25% discount' do
        offer_twentyfive = described_class.new(code: 'R01', items_to_qualify: 2,
                                               discount_percent: 25)
        line_items = {
          'R01' => { qty: 2, unit_price: BigDecimal('100.00') }
        }
        # 25% of 100 = 25.00
        expect(offer_twentyfive.discount_for(line_items)).to eq(BigDecimal('25.00'))
      end

      it 'handles 100% discount (BOGO)' do
        offer_bogo = described_class.new(code: 'B01', items_to_qualify: 2, discount_percent: 100)
        line_items = {
          'B01' => { qty: 2, unit_price: BigDecimal('10.00') }
        }
        # 100% of 10 = 10.00
        expect(offer_bogo.discount_for(line_items)).to eq(BigDecimal('10.00'))
      end
    end

    context 'with different items_to_qualify' do
      it 'handles buy 3 get discount' do
        offer_buy3 = described_class.new(code: 'G01', items_to_qualify: 3, discount_percent: 50)
        line_items = {
          'G01' => { qty: 6, unit_price: BigDecimal('24.95') }
        }
        # 2 groups * (50% of 24.95) = 2 * 12.475 = 24.95
        expect(offer_buy3.discount_for(line_items)).to eq(BigDecimal('24.95'))
      end
    end
  end

  describe 'rounding behavior' do
    it 'rounds discount using banker\'s rounding' do
      line_items = {
        'R01' => { qty: 2, unit_price: BigDecimal('32.95') }
      }
      # 50% of 32.95 = 16.475
      # Banker's rounding: 16.475 -> 16.48 (round to even)
      discount = offer.discount_for(line_items)
      expect(discount).to eq(BigDecimal('16.48'))
    end
  end
end
