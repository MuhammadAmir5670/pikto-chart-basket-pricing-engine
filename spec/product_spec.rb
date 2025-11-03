# frozen_string_literal: true

$LOAD_PATH.unshift File.expand_path('../lib', __dir__)

require 'product'

RSpec.describe Product do
  describe '#initialize' do
    context 'with valid parameters' do
      let(:product) { Product.new('R01', 'Red Widget', '32.95') }

      it 'sets the code' do
        expect(product.code).to eq('R01')
      end

      it 'sets the name' do
        expect(product.name).to eq('Red Widget')
      end

      it 'converts price to BigDecimal' do
        expect(product.price).to be_a(BigDecimal)
        expect(product.price).to eq(BigDecimal('32.95'))
      end
    end

    context 'with different price formats' do
      it 'handles string prices' do
        product = Product.new('G01', 'Green Widget', '24.95')
        expect(product.price).to eq(BigDecimal('24.95'))
      end

      it 'handles numeric prices' do
        product = Product.new('B01', 'Blue Widget', 7.95)
        expect(product.price).to eq(BigDecimal('7.95'))
      end

      it 'handles BigDecimal prices' do
        product = Product.new('X01', 'X Widget', BigDecimal('100.00'))
        expect(product.price).to eq(BigDecimal('100.00'))
      end
    end
  end

  describe 'attribute readers' do
    let(:product) { Product.new('TEST', 'Test Product', '99.99') }

    it 'provides read access to code' do
      expect(product).to respond_to(:code)
      expect(product.code).to eq('TEST')
    end

    it 'provides read access to name' do
      expect(product).to respond_to(:name)
      expect(product.name).to eq('Test Product')
    end

    it 'provides read access to price' do
      expect(product).to respond_to(:price)
      expect(product.price).to eq(BigDecimal('99.99'))
    end
  end
end
