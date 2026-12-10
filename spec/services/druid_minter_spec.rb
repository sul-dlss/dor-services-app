# frozen_string_literal: true

require 'rails_helper'

RSpec.describe DruidMinter do
  describe '.generate' do
    it 'returns a valid druid' do
      expect(DruidTools::Druid.valid?(described_class.generate, true)).to be true
    end
  end

  describe '.mint' do
    it 'returns and records a new druid' do
      druid = described_class.mint

      expect(DruidTools::Druid.valid?(druid, true)).to be true
      expect(MintedDruid.exists?(druid)).to be true
    end

    it 'retries when the druid was already minted' do
      MintedDruid.record('druid:bc123df4567')
      allow(described_class).to receive(:generate).and_return('druid:bc123df4567', 'druid:zz987yx6543')

      expect(described_class.mint).to eq 'druid:zz987yx6543'
    end

    it 'raises after too many attempts' do
      MintedDruid.record('druid:bc123df4567')
      allow(described_class).to receive(:generate).and_return('druid:bc123df4567')

      expect { described_class.mint }.to raise_error(described_class::Error, /after 25 attempts/)
      expect(described_class).to have_received(:generate).exactly(25).times
    end
  end
end
