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
end
