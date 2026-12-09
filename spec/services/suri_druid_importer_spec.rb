# frozen_string_literal: true

require 'rails_helper'

RSpec.describe SuriDruidImporter do
  let(:csv) do
    Tempfile.create(['suri', '.csv']).tap do |file|
      file.write(content)
      file.close
    end
  end

  after { FileUtils.rm_f(csv.path) }

  context 'with valid druids' do
    let(:content) do
      <<~CSV
        identifier,created_at
        bc123df4567,2017-08-25 14:55:38.123
        bc123df4568,2026-01-02 03:04:05
      CSV
    end

    before { MintedDruid.record('druid:bc123df4568') }

    it 'adds the druid: prefix, keeps created_at, and skips already minted druids' do
      expect(described_class.import(csv.path)).to eq 1
      expect(MintedDruid.find('druid:bc123df4567').created_at).to eq Time.zone.parse('2017-08-25 14:55:38.123')
      expect(described_class.import(csv.path)).to eq 0
    end
  end

  context 'with an invalid druid' do
    let(:content) { "identifier,created_at\nfoobar,2017-08-25 14:55:38\n" }

    it 'raises' do
      expect { described_class.import(csv.path) }.to raise_error(ArgumentError, 'Invalid druid: druid:foobar')
    end
  end
end
