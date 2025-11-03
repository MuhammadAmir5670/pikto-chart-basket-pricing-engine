# frozen_string_literal: true

$LOAD_PATH.unshift File.expand_path('../lib', __dir__)

require 'catalogue'
require 'product'

RSpec.describe Catalogue do
  let(:red_widget) { Product.new('R01', 'Red Widget', '32.95') }
  let(:green_widget) { Product.new('G01', 'Green Widget', '24.95') }
  let(:blue_widget) { Product.new('B01', 'Blue Widget', '7.95') }
  let(:products) { [red_widget, green_widget, blue_widget] }

  describe '#initialize' do
    it 'creates a catalogue from an array of products' do
      expect { Catalogue.new(products) }.not_to raise_error
    end

    it 'handles empty product list' do
      expect { Catalogue.new([]) }.not_to raise_error
    end
  end

  describe '#fetch' do
    let(:catalogue) { Catalogue.new(products) }

    context 'when product exists' do
      it 'returns the product by code' do
        product = catalogue.fetch('R01')
        expect(product).to eq(red_widget)
        expect(product.name).to eq('Red Widget')
        expect(product.price).to eq(BigDecimal('32.95'))
      end

      it 'returns different products correctly' do
        expect(catalogue.fetch('G01')).to eq(green_widget)
        expect(catalogue.fetch('B01')).to eq(blue_widget)
      end
    end

    context 'when product does not exist' do
      it 'raises ArgumentError with helpful message' do
        expect { catalogue.fetch('INVALID') }
          .to raise_error(ArgumentError, 'Unknown product code: INVALID')
      end

      it 'raises for nil code' do
        expect { catalogue.fetch(nil) }
          .to raise_error(ArgumentError, /Unknown product code/)
      end
    end

    context 'with edge cases' do
      it 'is case-sensitive' do
        expect { catalogue.fetch('r01') }
          .to raise_error(ArgumentError, 'Unknown product code: r01')
      end

      it 'handles empty string' do
        expect { catalogue.fetch('') }
          .to raise_error(ArgumentError, 'Unknown product code: ')
      end
    end
  end
end
