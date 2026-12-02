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

    context 'with structuredValue with all parts in common order' do
      let(:titles) do
        [
          {
            structuredValue: [
              {
                value: 'A',
                type: 'nonsorting characters'
              },
              {
                value: 'title',
                type: 'main title'
              },
              {
                value: 'a subtitle',
                type: 'subtitle'
              },
              {
                value: 'Vol. 1',
                type: 'part number'
              },
              {
                value: 'Supplement',
                type: 'part name'
              }
            ]
          }
        ]
      end

      it 'main_title_tenim is main title and nonsorting character' do
        expect(doc['main_title_tenim']).to eq ['A title']
      end

      it 'full_title_tenim is rebuilt structuredValue with punctuation' do
        expect(doc['full_title_tenim']).to eq ['A title : a subtitle. Vol. 1, Supplement']
      end

      it 'additional_titles_tenim is nil' do
        expect(doc['additional_titles_tenim']).to be_nil
      end

      it 'display_title_ss is rebuilt structuredValue with punctuation' do
        expect(doc['display_title_ss']).to eq 'A title : a subtitle. Vol. 1, Supplement'
      end

      it 'sort_title_ssidv omits nonsorting characters and punctuation and is downcased' do
        expect(doc['sort_title_ssidv']).to eq 'title a subtitle vol 1 supplement'
      end
    end

    context 'with structuredValue with parts in uncommon order' do
      # uses given field order; based on ckey 9803970
      let(:titles) do
        [
          {
            structuredValue: [
              {
                value: 'The',
                type: 'nonsorting characters'
              },
              {
                value: 'title',
                type: 'main title'
              },
              {
                value: 'Vol. 1',
                type: 'part number'
              },
              {
                value: 'Supplement',
                type: 'part name'
              },
              {
                value: 'a subtitle',
                type: 'subtitle'
              }
            ]
          }
        ]
      end

      it 'main_title_tenim is main title and nonsorting chars' do
        expect(doc['main_title_tenim']).to eq ['The title']
      end

      it 'full_title_tenim is rebuilt structured value in common order with punctuation' do
        expect(doc['full_title_tenim']).to eq ['The title : a subtitle. Vol. 1, Supplement']
      end

      it 'additional_titles_tenim is nil' do
        expect(doc['additional_titles_tenim']).to be_nil
      end

      it 'display_title_ss is rebuilt structured value in common order with punctuation' do
        expect(doc['display_title_ss']).to eq 'The title : a subtitle. Vol. 1, Supplement'
      end

      # unlike full_title_tenim, the sort title puts the parts in the common order
      it 'sort_title_ssidv omits nonsorting characters and punctuation and is downcased' do
        expect(doc['sort_title_ssidv']).to eq 'title a subtitle vol 1 supplement'
      end
    end

    context 'with structuredValue with nonsorting character count' do
      let(:titles) do
        [
          {
            structuredValue: [
              {
                value: "L'",
                type: 'nonsorting characters'
              },
              {
                value: 'autre title',
                type: 'main title'
              }
            ],
            note: [
              {
                value: '2',
                type: 'nonsorting character count'
              }
            ]
          }
        ]
      end

      # it does not force a space separator
      it 'main_title_tenim includes nonsorting chars without extra space' do
        expect(doc['main_title_tenim']).to eq ['L\'autre title']
      end

      it 'full_title_tenim includes nonsorting chars without extra space' do
        expect(doc['full_title_tenim']).to eq ['L\'autre title']
      end

      it 'additional_titles_tenim is nil' do
        expect(doc['additional_titles_tenim']).to be_nil
      end

      # it does not force a space separator
      it 'display_title_ss includes nonsorting chars without extra space' do
        expect(doc['display_title_ss']).to eq 'L\'autre title'
      end

      it 'sort_title_ssidv omits the counted nonsorting characters' do
        expect(doc['sort_title_ssidv']).to eq 'autre title'
      end
    end

    context 'with structuredValue with nonsorting characters not first' do
      let(:titles) do
        [
          {
            structuredValue: [
              {
                value: 'Series 1',
                type: 'part number'
              },
              {
                value: 'A',
                type: 'nonsorting characters'
              },
              {
                value: 'Title',
                type: 'main title'
              }
            ]
          }
        ]
      end

      it 'main_title_tenim is main title with nonsorting characters' do
        expect(doc['main_title_tenim']).to eq ['A Title']
      end

      it 'full_title_tenim is reconstructed value in common order with punctuation' do
        expect(doc['full_title_tenim']).to eq ['A Title. Series 1']
      end

      it 'additional_titles_tenim is nil' do
        expect(doc['additional_titles_tenim']).to be_nil
      end

      it 'display_title_ss is reconstructed value in common order with punctuation added' do
        expect(doc['display_title_ss']).to eq 'A Title. Series 1'
      end

      # unlike display_title_ss, the sort title leads with the main title, so the
      # nonsorting characters are the ones actually dropped
      it 'sort_title_ssidv omits the nonsorting characters' do
        expect(doc['sort_title_ssidv']).to eq 'title series 1'
      end
    end

    context 'with structuredValue for uniform title' do
      let(:titles) do
        [
          {
            value: 'Title',
            type: 'uniform',
            note: [
              {
                value: 'Author, An',
                type: 'associated name'
              }
            ]
          }
        ]
      end
      let(:contributors) do
        [
          { name: [{ value: 'Author, An' }] }
        ]
      end
      let(:description) do
        {
          title: titles,
          contributor: contributors,
          purl: "https://purl.stanford.edu/#{bare_druid}"
        }
      end

      it 'main_title_tenim is value of the only title without associated name note' do
        expect(doc['main_title_tenim']).to eq ['Title']
      end

      it 'full_title_tenim is the only title, prefixed by the associated name' do
        expect(doc['full_title_tenim']).to eq ['Author, An. Title']
      end

      it 'additional_titles_tenim is nil' do
        expect(doc['additional_titles_tenim']).to be_nil
      end

      it 'display_title_ss is the only title, prefixed by the associated name' do
        expect(doc['display_title_ss']).to eq 'Author, An. Title'
      end

      it 'sort_title_ssidv is the only title, prefixed by the associated name' do
        expect(doc['sort_title_ssidv']).to eq 'author an title'
      end
    end

    context 'with structuredValue containing punctuation/space in individual values' do
      let(:titles) do
        [
          {
            structuredValue: [
              {
                value: 'Title.',
                type: 'main title'
              },
              {
                value: ':subtitle /',
                type: 'subtitle'
              }
            ]
          }
        ]
      end

      # cocina-display keeps punctuation within individual values
      it 'main_title_tenim is main title only' do
        expect(doc['main_title_tenim']).to eq ['Title.']
      end

      it 'full_title_tenim is reconstructed value' do
        expect(doc['full_title_tenim']).to eq ['Title. : :subtitle ']
      end

      it 'additional_titles_tenim is value(s) is nil' do
        expect(doc['additional_titles_tenim']).to be_nil
      end

      it 'display_title_ss is reconstructed value with trailing punctuation removed' do
        expect(doc['display_title_ss']).to eq 'Title. : :subtitle '
      end

      it 'sort_title_ssidv drops the punctuation and collapses the resulting whitespace' do
        expect(doc['sort_title_ssidv']).to eq 'title subtitle'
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

    context 'with diacritics in the title' do
      let(:titles) { [{ value: 'Émile Zola & Cie' }] }

      # the sort title is decomposed (NFD) so that diacritics survive punctuation stripping
      it 'sort_title_ssidv keeps the diacritics and drops the punctuation' do
        expect(doc['sort_title_ssidv']).to eq 'émile zola cie'.unicode_normalize(:nfd)
      end
    end
  end
end
