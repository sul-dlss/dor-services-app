# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Indexing::Builders::DescriptiveAccessSearchTextBuilder do
  subject(:text) { described_class.build(description) }

  let(:description) do
    Cocina::Models::Description.new(
      {
        title: [{ value: 'Title' }],
        purl: 'https://purl.stanford.edu/bc123df4567',
        access:,
        relatedResource: related_resource
      }.compact
    )
  end
  let(:related_resource) { nil }

  context 'with all descriptive access attributes' do
    let(:access) do
      {
        url: [
          {
            value: 'https://example.com/old-site',
            displayLabel: 'Online version',
            note: [{ value: 'Site no longer maintained' }]
          }
        ],
        physicalLocation: [
          { value: 'Stanford University. Libraries. Department of Special Collections', type: 'repository' },
          { value: 'M0123 Box 4', type: 'shelf locator' }
        ],
        digitalLocation: [{ value: '/old/server/path' }],
        accessContact: [{ value: 'old-contact@example.com', type: 'email', displayLabel: 'Contact' }],
        digitalRepository: [{ value: 'Stanford Digital Repository' }],
        note: [{ value: 'Ask at the circulation desk' }]
      }
    end

    it 'collects the values, including notes nested under values, but not labels or types' do
      expect(text).to eq [
        'https://example.com/old-site',
        'Site no longer maintained',
        'Stanford University. Libraries. Department of Special Collections',
        'M0123 Box 4',
        '/old/server/path',
        'old-contact@example.com',
        'Stanford Digital Repository',
        'Ask at the circulation desk'
      ]
    end
  end

  context 'with structured, parallel and grouped values' do
    let(:access) do
      {
        physicalLocation: [
          { structuredValue: [{ value: 'Box 1' }, { value: 'Folder 2' }] },
          { parallelValue: [{ value: 'Bibliothèque' }, { value: 'Library' }] },
          { groupedValue: [{ value: 'Special Collections' }] }
        ]
      }
    end

    it 'collects the nested values' do
      expect(text).to eq ['Box 1', 'Folder 2', 'Bibliothèque', 'Library', 'Special Collections']
    end
  end

  context 'with a related resource that has access' do
    let(:access) { { accessContact: [{ value: 'item@example.com', type: 'email' }] } }
    let(:related_resource) do
      [
        { title: [{ value: 'Related' }], access: { accessContact: [{ value: 'related@example.com', type: 'email' }] } },
        { title: [{ value: 'Related without access' }] }
      ]
    end

    it 'collects the values from both' do
      expect(text).to eq ['item@example.com', 'related@example.com']
    end
  end

  context 'without descriptive access' do
    let(:access) { nil }

    it 'returns no text' do
      expect(text).to eq []
    end
  end

  context 'without a description' do
    let(:description) { nil }

    it 'returns no text' do
      expect(text).to eq []
    end
  end
end
