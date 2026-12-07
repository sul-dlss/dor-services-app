# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Migrators::PreviewTest do
  it 'is dry run only' do
    expect(described_class.dryrun_only?).to be true
  end

  describe '#migrate' do
    subject(:migrated) do
      described_class.new(model_hash: model_hash.deep_dup, valid: true, opened_version: true,
                          last_closed_version: false, head_version: true).migrate
    end

    let(:model_hash) do
      { 'externalIdentifier' => druid, 'description' => { 'title' => [{ 'value' => 'Title' }] } }
    end

    context 'with a druid ending in 0 or 1' do
      let(:druid) { 'druid:bc123df4561' }

      it 'appends to the title' do
        expect(migrated['description']['title'].first['value']).to eq 'Title [migration test]'
      end
    end

    context 'with a druid ending in 0 or 1 and a structured title' do
      let(:druid) { 'druid:bc123df4560' }
      let(:model_hash) do
        { 'externalIdentifier' => druid,
          'description' => { 'title' => [{ 'structuredValue' => [{ 'value' => 'Title', 'type' => 'main title' }] }] } }
      end

      it 'does not change the object' do
        expect(migrated).to eq model_hash
      end
    end

    context 'with a druid ending in 2 or 3' do
      let(:druid) { 'druid:bc123df4563' }

      it 'adds an abstract note' do
        expect(migrated['description']['note']).to eq [{ 'type' => 'abstract', 'value' => 'Migration test note' }]
      end
    end

    context 'with a druid ending in 4' do
      let(:druid) { 'druid:bc123df4564' }

      it 'adds an admin metadata note' do
        expect(migrated['description']['adminMetadata']['note']).to eq [{ 'value' => 'Migration test admin note' }]
      end
    end

    context 'with a druid ending in 5' do
      let(:druid) { 'druid:bc123df4565' }

      it 'adds an unknown property' do
        expect(migrated['description']['migrationTest']).to be true
      end
    end

    context 'with a druid ending in 6' do
      let(:druid) { 'druid:bc123df4566' }

      it 'raises' do
        expect { migrated }.to raise_error('Migration test error')
      end
    end

    context 'with a druid ending in 7, 8 or 9' do
      let(:druid) { 'druid:bc123df4568' }

      it 'does not change the object' do
        expect(migrated).to eq model_hash
      end
    end

    context 'without a description' do
      let(:druid) { 'druid:bc123df4561' }
      let(:model_hash) { { 'externalIdentifier' => druid } }

      it 'does not change the object' do
        expect(migrated).to eq model_hash
      end
    end
  end

  describe 'with Migrators::MigrationPreview' do
    subject(:result) { Migrators::MigrationPreview.call(migrator_class: described_class, repository_object:) }

    let(:repository_object) do
      create(:repository_object, :with_repository_object_version, external_identifier: druid)
    end

    {
      'druid:bc123df4561' => 'MIGRATED',
      'druid:bc123df4562' => 'MIGRATED',
      'druid:bc123df4564' => 'MIGRATED',
      'druid:bc123df4565' => 'INVALID',
      'druid:bc123df4566' => 'ERROR',
      'druid:bc123df4567' => 'UNCHANGED'
    }.each do |test_druid, status|
      context "with #{test_druid}" do
        let(:druid) { test_druid }

        it "has status #{status}" do
          expect(result.status).to eq status
        end
      end
    end

    context 'with a druid ending in 4' do
      let(:druid) { 'druid:bc123df4564' }

      it 'keeps the change when serialized' do
        original_json, migrated_json = result.json_pair
        expect(migrated_json).not_to eq original_json
        expect(JSON.parse(migrated_json).dig('description', 'adminMetadata', 'note'))
          .to include(include('value' => 'Migration test admin note'))
      end
    end
  end
end
