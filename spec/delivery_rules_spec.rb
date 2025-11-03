# frozen_string_literal: true

$LOAD_PATH.unshift File.expand_path('../lib', __dir__)

require 'delivery_rules'

RSpec.describe DeliveryRules do
  describe DeliveryRules::Tier do
    describe '#initialize' do
      it 'creates a tier with max_subtotal and fee' do
        tier = DeliveryRules::Tier.new(max_subtotal: '50', fee: '4.95')
        expect(tier.max_subtotal).to eq(BigDecimal('50'))
        expect(tier.fee).to eq(BigDecimal('4.95'))
      end

      it 'handles nil max_subtotal for unlimited tier' do
        tier = DeliveryRules::Tier.new(max_subtotal: nil, fee: '0')
        expect(tier.max_subtotal).to be_nil
        expect(tier.fee).to eq(BigDecimal('0'))
      end

      it 'converts string values to BigDecimal' do
        tier = DeliveryRules::Tier.new(max_subtotal: '100', fee: '2.50')
        expect(tier.max_subtotal).to be_a(BigDecimal)
        expect(tier.fee).to be_a(BigDecimal)
      end
    end
  end

  describe '#fee_for' do
    let(:tiers) do
      [
        DeliveryRules::Tier.new(max_subtotal: '50', fee: '4.95'),
        DeliveryRules::Tier.new(max_subtotal: '90', fee: '2.95'),
        DeliveryRules::Tier.new(max_subtotal: nil, fee: '0')
      ]
    end
    let(:rules) { DeliveryRules.new(tiers) }

    context 'when subtotal is below first tier' do
      it 'charges first tier fee' do
        expect(rules.fee_for('0')).to eq(BigDecimal('4.95'))
        expect(rules.fee_for('25.00')).to eq(BigDecimal('4.95'))
        expect(rules.fee_for('49.99')).to eq(BigDecimal('4.95'))
      end
    end

    context 'when subtotal is in middle tier' do
      it 'charges middle tier fee' do
        expect(rules.fee_for('50.00')).to eq(BigDecimal('2.95'))
        expect(rules.fee_for('70.00')).to eq(BigDecimal('2.95'))
        expect(rules.fee_for('89.99')).to eq(BigDecimal('2.95'))
      end
    end

    context 'when subtotal is above all tiers' do
      it 'charges free delivery' do
        expect(rules.fee_for('90.00')).to eq(BigDecimal('0'))
        expect(rules.fee_for('100.00')).to eq(BigDecimal('0'))
        expect(rules.fee_for('1000.00')).to eq(BigDecimal('0'))
      end
    end

    context 'with boundary values' do
      it 'uses strict less-than comparison' do
        expect(rules.fee_for('49.99')).to eq(BigDecimal('4.95'))
        expect(rules.fee_for('50.00')).to eq(BigDecimal('2.95'))
        expect(rules.fee_for('89.99')).to eq(BigDecimal('2.95'))
        expect(rules.fee_for('90.00')).to eq(BigDecimal('0'))
      end
    end

    context 'with different input formats' do
      it 'handles BigDecimal input' do
        expect(rules.fee_for(BigDecimal('25'))).to eq(BigDecimal('4.95'))
      end

      it 'handles string input' do
        expect(rules.fee_for('25')).to eq(BigDecimal('4.95'))
      end

      it 'handles numeric input' do
        expect(rules.fee_for(25)).to eq(BigDecimal('4.95'))
      end
    end
  end

  describe 'integration scenarios' do
    context 'with single tier (flat rate)' do
      let(:rules) { DeliveryRules.new([DeliveryRules::Tier.new(max_subtotal: nil, fee: '5.00')]) }

      it 'charges flat rate for all amounts' do
        expect(rules.fee_for('10')).to eq(BigDecimal('5.00'))
        expect(rules.fee_for('100')).to eq(BigDecimal('5.00'))
        expect(rules.fee_for('1000')).to eq(BigDecimal('5.00'))
      end
    end

    context 'with two tiers' do
      let(:rules) do
        DeliveryRules.new([
                            DeliveryRules::Tier.new(max_subtotal: '75', fee: '3.99'),
                            DeliveryRules::Tier.new(max_subtotal: nil, fee: '0')
                          ])
      end

      it 'charges correctly based on threshold' do
        expect(rules.fee_for('50')).to eq(BigDecimal('3.99'))
        expect(rules.fee_for('75')).to eq(BigDecimal('0'))
        expect(rules.fee_for('100')).to eq(BigDecimal('0'))
      end
    end
  end
end
