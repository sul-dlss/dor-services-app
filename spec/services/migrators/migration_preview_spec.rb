# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Migrators::MigrationPreview do
  subject(:result) { described_class.call(migrator_class:, repository_object:) }

  let(:repository_object) { create(:repository_object, :with_repository_object_version) }
  let(:druid) { repository_object.external_identifier }
  let(:original_title) { repository_object.head_version.description['title'].first['value'] }

  # Appends the version flags it was called with to the title.
  let(:migrator_class) do
    stub_const(
      'Migrators::TestMigrator',
      Class.new(Migrators::Base) do
        def migrate
          flags = { opened: opened_version?, last_closed: last_closed_version?, head: head_version?, valid: valid? }
          model_hash['description']['title'].first['value'] += " migrated #{flags.to_json}"
          model_hash
        end
      end
    )
  end

  def migrated_title
    result.migrated['description']['title'].first['value']
  end

  context 'when the migration changes the object' do
    it 'returns the original and migrated cocina without persisting' do
      expect(result.status).to eq 'MIGRATED'
      expect(result).to be_changed
      expect(result.druid).to eq druid
      expect(result.original_valid).to be true
      expect(result.original['description']['title'].first['value']).to eq original_title
      expect(migrated_title).to eq "#{original_title} migrated " \
                                   '{"opened":true,"last_closed":false,"head":true,"valid":true}'
      expect(result.original['externalIdentifier']).to eq druid
      expect(repository_object.reload.head_version.description['title'].first['value']).to eq original_title
    end
  end

  context 'when the migration does not change the object' do
    let(:migrator_class) do
      stub_const('Migrators::TestMigrator', Class.new(Migrators::Base) { def migrate = model_hash })
    end

    it 'returns UNCHANGED' do
      expect(result.status).to eq 'UNCHANGED'
      expect(result).not_to be_changed
      expect(result.migrated).to eq result.original
    end
  end

  context 'when the migrated object is invalid' do
    let(:migrator_class) do
      stub_const('Migrators::TestMigrator', Class.new(Migrators::Base) do
        def migrate
          model_hash['description']['bogus'] = 'not allowed'
          model_hash
        end
      end)
    end

    it 'returns INVALID with the migrated cocina' do
      expect(result.status).to eq 'INVALID'
      expect(result).to be_changed
      expect(result.message).to be_present
      expect(result.migrated['description']['bogus']).to eq 'not allowed'
    end
  end

  context 'when the migrator raises' do
    let(:migrator_class) do
      stub_const('Migrators::TestMigrator', Class.new(Migrators::Base) { def migrate = raise('oops') })
    end

    it 'returns ERROR without migrated cocina' do
      expect(result.status).to eq 'ERROR'
      expect(result.message).to eq 'oops'
      expect(result.migrated).to be_nil
    end
  end

  context 'when the object is closed' do
    let(:repository_object) { create(:repository_object, :with_repository_object_version, :closed) }

    it 'migrates the head version as the last closed version' do
      expect(migrated_title).to end_with '{"opened":false,"last_closed":true,"head":true,"valid":true}'
      expect(result.migrated['version']).to eq result.original['version']
    end

    context 'when the migrator versions objects' do
      before do
        migrator_class.define_singleton_method(:migration_strategy) { :commit_with_version }
      end

      it 'migrates as if a new version were opened' do
        expect(migrated_title).to end_with '{"opened":true,"last_closed":false,"head":true,"valid":true}'
        expect(result.migrated['version']).to eq result.original['version'] + 1
        expect(result.version).to eq result.original['version'] + 1
      end
    end
  end

  context 'when the object has the migration tag' do
    before do
      migrator_class.define_singleton_method(:migration_tag) { 'Migration : Test' }
      allow(AdministrativeTags).to receive(:exist?).with(identifier: druid, tag: 'Migration : Test').and_return(true)
    end

    it 'returns SKIPPED with the original as the migrated cocina' do
      expect(result.status).to eq 'SKIPPED'
      expect(result.migrated).to eq result.original
    end
  end

  describe '#json_pair' do
    it 'serializes via Cocina models, as bin/export-cocina-head-versions does' do
      original_json, migrated_json = result.json_pair
      expect(original_json).to eq repository_object.head_version.to_cocina(validate: false).to_json
      expect(JSON.parse(migrated_json).dig('description', 'title', 0, 'value')).to start_with original_title
    end

    context 'when either cannot be built into a Cocina model' do
      let(:migrator_class) do
        stub_const('Migrators::TestMigrator', Class.new(Migrators::Base) do
          def migrate
            model_hash['description']['bogus'] = 'not allowed'
            model_hash
          end
        end)
      end

      it 'serializes both as stored' do
        expect(result.json_pair).to eq [result.original.to_json, result.migrated.to_json]
      end
    end
  end

  describe '#to_csv_row' do
    it 'returns the report row' do
      expect(result.to_csv_row).to eq [druid, 1, 'MIGRATED', true, nil]
    end
  end
end
