# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Indexing::Indexers::DefaultObjectRightsIndexer do
  let(:access_template) do
    {
      useAndReproductionStatement: 'Rights are owned by Stanford University Libraries.',
      copyright: 'Additional copyright info',
      view: 'location-based',
      download: 'location-based',
      location: 'spec'
    }
  end

  let(:cocina_apo) do
    build(:admin_policy, id: 'druid:bb123cd4567').new(
      administrative: {
        hasAdminPolicy: 'druid:hv992ry2431',
        hasAgreement: 'druid:bb033gt0615',
        accessTemplate: access_template
      }
    )
  end

  describe '#to_solr' do
    let(:indexer) do
      Indexing::Indexers::CompositeIndexer.new(
        described_class
      ).new(id: 'druid:bb123cd4567', cocina: cocina_apo)
    end
    let(:doc) { indexer.to_solr }

    it 'makes a solr doc' do
      expected_text = [
        'Additional copyright info',
        'Rights are owned by Stanford University Libraries.'
      ]
      expect(doc).to match a_hash_including(
        'use_statement_ssim' => 'Rights are owned by Stanford University Libraries.',
        'copyright_ssim' => 'Additional copyright info',
        'access_text_unstemmed_im' => expected_text,
        'access_tenim' => expected_text,
        'rights_descriptions_ssimdv' => 'dark',
        'default_rights_descriptions_ssim' => ['location: spec']
      )
    end

    context 'when only copyright is present' do
      let(:access_template) do
        {
          copyright: 'Additional copyright info',
          view: 'world',
          download: 'world'
        }
      end

      it 'indexes copyright into access search text fields and omits use_statement_ssim' do
        expect(doc).to include(
          'copyright_ssim' => 'Additional copyright info',
          'access_text_unstemmed_im' => ['Additional copyright info'],
          'access_tenim' => ['Additional copyright info']
        )
        expect(doc).not_to have_key('use_statement_ssim')
      end
    end

    context 'when only useAndReproductionStatement is present' do
      let(:access_template) do
        {
          useAndReproductionStatement: 'Rights are owned by Stanford University Libraries.',
          view: 'world',
          download: 'world'
        }
      end

      it 'indexes useAndReproductionStatement into access search text fields and omits copyright_ssim' do
        expect(doc).to include(
          'use_statement_ssim' => 'Rights are owned by Stanford University Libraries.',
          'access_text_unstemmed_im' => ['Rights are owned by Stanford University Libraries.'],
          'access_tenim' => ['Rights are owned by Stanford University Libraries.']
        )
        expect(doc).not_to have_key('copyright_ssim')
      end
    end

    context 'when neither copyright nor useAndReproductionStatement is present' do
      let(:access_template) do
        {
          view: 'world',
          download: 'world'
        }
      end

      it 'omits access search text fields' do
        expect(doc).not_to have_key('access_text_unstemmed_im')
        expect(doc).not_to have_key('access_tenim')
        expect(doc).not_to have_key('copyright_ssim')
        expect(doc).not_to have_key('use_statement_ssim')
      end
    end

    context 'with descriptive access' do
      let(:cocina_apo) do
        apo = build(:admin_policy, id: 'druid:bb123cd4567')
        apo.new(
          administrative: {
            hasAdminPolicy: 'druid:hv992ry2431',
            hasAgreement: 'druid:bb033gt0615',
            accessTemplate: access_template
          },
          description: apo.description.to_h.merge(
            access: { accessContact: [{ value: 'old-contact@example.com', type: 'email' }] }
          )
        )
      end

      it 'indexes the descriptive access after the access statements' do
        expected_text = [
          'Additional copyright info',
          'Rights are owned by Stanford University Libraries.',
          'old-contact@example.com'
        ]
        expect(doc).to include(
          'access_text_unstemmed_im' => expected_text,
          'access_tenim' => expected_text
        )
      end
    end
  end
end
