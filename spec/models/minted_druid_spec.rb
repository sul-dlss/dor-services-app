# frozen_string_literal: true

require 'rails_helper'

RSpec.describe MintedDruid do
  describe '.record' do
    it 'records a new druid' do
      expect(described_class.record('druid:bc123df4567')).to eq 'druid:bc123df4567'
      expect(described_class.find('druid:bc123df4567').created_at).to be_present
    end

    it 'does not record an already minted druid' do
      described_class.record('druid:bc123df4567')

      expect(described_class.record('druid:bc123df4567')).to be_nil
      expect(described_class.count).to eq 1
    end
  end
end
