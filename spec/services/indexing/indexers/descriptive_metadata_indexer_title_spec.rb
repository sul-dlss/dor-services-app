# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Indexing::Indexers::DescriptiveMetadataIndexer do
  subject(:indexer) { described_class.new(cocina:) }

  let(:bare_druid) { 'qy781dy0220' }
  let(:druid) { "druid:#{bare_druid}" }
  let(:titles) { [{ value: 'override me' }] }
  let(:doc) { indexer.to_solr }
  let(:description) do
    {
      title: titles,
      purl: "https://purl.stanford.edu/#{bare_druid}"
    }
  end
  let(:cocina) { build(:dro, id: druid).new(description:) }

  describe 'title mappings from Cocina to Solr' do
    # 'main_title_tenim' => main_title, # for searching; 2 more field types are copyFields in solr schema.xml
    # (to improve search results)
    # 'full_title_tenim' => full_title, # for searching; 1 more field type is copyField in solr schema.xml
    # 'additional_titles_tenim' => additional_titles, # for searching; 1 more field type is copyField in solr schema.xml
    # 'display_title_ss' => display_title, # for display in Argo
    # 'sort_title_ssidv' => sort_title, # for sorting in Argo b-3

    context 'with multiple typed and untyped simple title values, one status primary' do
      let(:titles) do
        [
          {
            value: 'Not Primary'
          },
          {
            value: 'Primary Title',
            type: 'translated',
            status: 'primary'
          }
        ]
      end

      it 'main_title_tenim is value with status primary' do
        expect(doc['main_title_tenim']).to eq ['Primary Title']
      end

      it 'full_title_tenim is value with status primary' do
        expect(doc['full_title_tenim']).to eq ['Primary Title']
      end

      it 'additional_titles_tenim is value(s) without status primary' do
        expect(doc['additional_titles_tenim']).to eq ['Not Primary']
      end

      it 'display_title_ss is value with status primary' do
        expect(doc['display_title_ss']).to eq 'Primary Title'
      end

      it 'sort_title_ssidv is downcased value with status primary' do
        expect(doc['sort_title_ssidv']).to eq 'primary title'
      end
    end

    context 'with parallelValue with primary on (whole) parallelValue' do
      let(:titles) do
        [
          {
            parallelValue: [
              {
                value: 'Title 1'
              },
              {
                value: 'Title 2'
              }
            ],
            status: 'primary'
          }
        ]
      end

      it 'main_title_tenim is both parallel values' do
        expect(doc['main_title_tenim']).to eq ['Title 1', 'Title 2']
      end

      it 'full_title_tenim is both parallel values' do
        expect(doc['full_title_tenim']).to eq ['Title 1', 'Title 2']
      end

      it 'additional_titles_tenim is nil' do
        expect(doc['additional_titles_tenim']).to be_nil
      end

      it 'display_title_ss is first parallel value' do
        expect(doc['display_title_ss']).to eq 'Title 1'
      end

      it 'sort_title_ssidv is the first parallel value, downcased' do
        expect(doc['sort_title_ssidv']).to eq 'title 1'
      end
    end

    context 'with only typed titles, none of them primary' do
      let(:titles) do
        [
          { value: 'Zebra', type: 'uniform' },
          { value: 'Apple', type: 'alternative' }
        ]
      end

      it 'display_title_ss falls back to the first title' do
        expect(doc['display_title_ss']).to eq 'Zebra'
      end

      it 'sort_title_ssidv falls back to the same title display_title_ss uses' do
        expect(doc['sort_title_ssidv']).to eq 'zebra'
      end
    end
  end
end
