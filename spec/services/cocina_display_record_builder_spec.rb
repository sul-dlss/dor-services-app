# frozen_string_literal: true

require 'rails_helper'

RSpec.describe CocinaDisplayRecordBuilder do
  subject(:record) { described_class.build(cocina) }

  context 'with a cocina object' do
    let(:cocina) { build(:dro, title: 'Test DRO') }

    it 'builds a record without structural metadata' do
      expect(record).to be_a(CocinaDisplay::CocinaRecord)
      expect(record.primary_title.to_s).to eq 'Test DRO'
      expect(record.cocina_doc).not_to have_key('structural')
    end
  end

  context 'with invalid cocina' do
    let(:cocina) { Dor::Services::Client::InvalidCocina.new(build(:dro, title: 'Invalid DRO').to_h) }

    it 'builds a record without structural metadata' do
      expect(record.primary_title.to_s).to eq 'Invalid DRO'
      expect(record.cocina_doc).not_to have_key('structural')
    end
  end

  describe '.display_title' do
    let(:collection) { build(:collection) }
    let(:cocina) do
      collection.new(description: collection.description.new(title: [{ value: 'Uniform', type: 'uniform' }]))
    end

    it 'falls back to the first title when none is primary or untyped' do
      expect(described_class.display_title(cocina)).to eq 'Uniform'
    end
  end
end
