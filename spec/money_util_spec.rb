# frozen_string_literal: true

$LOAD_PATH.unshift File.expand_path('../lib', __dir__)

require 'money_util'

RSpec.describe MoneyUtil do
  describe '.dec' do
    context 'when given a BigDecimal' do
      it 'returns the same BigDecimal' do
        value = BigDecimal('10.50')
        expect(MoneyUtil.dec(value)).to eq(value)
      end
    end

    context 'when given a String' do
      it 'converts to BigDecimal' do
        result = MoneyUtil.dec('10.50')
        expect(result).to be_a(BigDecimal)
        expect(result).to eq(BigDecimal('10.50'))
      end
    end

    context 'when given a Numeric' do
      it 'converts integer to BigDecimal' do
        result = MoneyUtil.dec(10)
        expect(result).to be_a(BigDecimal)
        expect(result).to eq(BigDecimal('10'))
      end

      it 'converts float to BigDecimal' do
        result = MoneyUtil.dec(10.50)
        expect(result).to be_a(BigDecimal)
      end
    end

    context 'when given an unsupported type' do
      it 'raises ArgumentError' do
        expect { MoneyUtil.dec(nil) }.to raise_error(ArgumentError, /Unsupported money value/)
        expect { MoneyUtil.dec([]) }.to raise_error(ArgumentError, /Unsupported money value/)
        expect { MoneyUtil.dec({}) }.to raise_error(ArgumentError, /Unsupported money value/)
      end
    end
  end

  describe '.format' do
    context 'when rounding down' do
      it 'formats with two decimal places' do
        expect(MoneyUtil.format('10.5')).to eq('10.50')
        expect(MoneyUtil.format('10')).to eq('10.00')
        expect(MoneyUtil.format('10.999')).to eq('10.99')
      end

      it 'rounds down to 2 decimals' do
        expect(MoneyUtil.format('10.999')).to eq('10.99')
        expect(MoneyUtil.format('10.995')).to eq('10.99')
        expect(MoneyUtil.format('10.991')).to eq('10.99')
      end
    end

    context 'with BigDecimal input' do
      it 'formats correctly' do
        expect(MoneyUtil.format(BigDecimal('32.95'))).to eq('32.95')
      end
    end

    context 'with various amounts' do
      it 'handles zero' do
        expect(MoneyUtil.format('0')).to eq('0.00')
      end

      it 'handles large amounts' do
        expect(MoneyUtil.format('1000.999')).to eq('1000.99')
      end
    end
  end

  describe '.dec_or_nil' do
    context 'when value is nil' do
      it 'returns nil' do
        expect(MoneyUtil.dec_or_nil(nil)).to be_nil
      end
    end

    context 'when value is not nil' do
      it 'converts to BigDecimal' do
        result = MoneyUtil.dec_or_nil('10.50')
        expect(result).to be_a(BigDecimal)
        expect(result).to eq(BigDecimal('10.50'))
      end
    end
  end
end
