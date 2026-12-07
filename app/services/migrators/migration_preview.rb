# frozen_string_literal: true

module Migrators
  # Produces the original and migrated cocina for a RepositoryObject's head version, without persisting,
  # versioning or publishing anything. Used by bin/export-migrated-cocina to create before/after datasets
  # for checking the effect of a migration on consumers (e.g., cocina_display).
  #
  # The migrator is called the same way Migrators::MigrationRunner calls it for the head version, including
  # the version flags. For versioning migrators (commit_with_version, cocina_update), a closed object is
  # migrated as if a new version had been opened, so the migrated cocina has the incremented version number.
  #
  # Both original and migrated cocina are returned as hashes (not built into Cocina models) so that the
  # original is available even if it is no longer valid under the version of cocina-models in use.
  # See Result#json_pair for serialization.
  class MigrationPreview
    Result = Struct.new(:druid, :version, :status, :message, :original_valid, :original, :migrated) do
      # @return [Boolean] true if the migrated cocina differs from the original
      def changed?
        %w[MIGRATED INVALID].include?(status)
      end

      # @return [Array] row for the report CSV
      def to_csv_row
        [druid, version, status, original_valid, message]
      end

      # Original and migrated cocina as JSON. When both can be built into Cocina models, they are serialized from
      # the models (as by bin/export-cocina-head-versions, which fills in defaults such as empty arrays).
      # Otherwise (e.g., the original has an attribute removed from the current cocina-models), both are
      # serialized as stored, so that the pair remains comparable.
      # @return [Array(String, String)]
      def json_pair
        [original, migrated].map { |model_hash| Cocina::Models.build(model_hash, validate: false).to_json }
      rescue Cocina::Models::Error, Dry::Struct::Error
        [original.to_json, migrated.to_json]
      end
    end

    CSV_HEADERS = %w[druid version status original_valid message].freeze

    # @param migrator_class [Class] a subclass of Migrators::Base
    # @param repository_object [RepositoryObject]
    # @return [Result]
    def self.call(migrator_class:, repository_object:)
      new(migrator_class:, repository_object:).call
    end

    def initialize(migrator_class:, repository_object:)
      @migrator_class = migrator_class
      @repository_object = repository_object
    end

    def call
      return result(status: 'NO_COCINA') unless head_version&.has_cocina?

      @original = head_version.to_h.deep_stringify_keys.freeze
      return result(status: 'SKIPPED', message: 'Migration tag present', migrated: original) if tagged?

      @original_valid = valid?(original)
      migrated_result(migrate)
    rescue StandardError => e
      result(status: 'ERROR', message: e.message)
    end

    private

    attr_reader :migrator_class, :repository_object, :original, :original_valid

    def migrated_result(migrated)
      return result(status: 'UNCHANGED', migrated:) if migrated == base_model_hash

      validation_error = validation_error(migrated)
      result(status: validation_error ? 'INVALID' : 'MIGRATED', message: validation_error, migrated:)
    end

    def head_version
      repository_object.head_version
    end

    def tagged?
      migrator_class.migration_tag &&
        AdministrativeTags.exist?(identifier: repository_object.external_identifier, tag: migrator_class.migration_tag)
    end

    # A versioning migration of a closed object migrates a new version opened from the last closed version.
    def new_version?
      migrator_class.version? && !repository_object.open?
    end

    # The model hash passed to the migrator.
    def base_model_hash
      @base_model_hash ||= if new_version?
                             original.merge('version' => original['version'] + 1).freeze
                           else
                             original
                           end
    end

    # Calls the migrator with the same version flags that Migrators::MigrationRunner would for the head version.
    def migrate
      migrator_class.new(model_hash: base_model_hash.deep_dup, valid: original_valid,
                         opened_version: new_version? || version?(repository_object.opened_version),
                         last_closed_version: !new_version? && version?(repository_object.last_closed_version),
                         head_version: true).migrate
    end

    # @return [Boolean] true if repository_object_version is the version being migrated
    def version?(repository_object_version)
      base_model_hash['version'] == repository_object_version&.version
    end

    def valid?(model_hash)
      validation_error(model_hash).nil?
    end

    # @return [String, nil] the validation error message, or nil if valid
    def validation_error(model_hash)
      Cocina::Models.build(model_hash)
      nil
    rescue Cocina::Models::ValidationError, Dry::Struct::Error => e
      e.message
    end

    def result(status:, message: nil, migrated: nil)
      Result.new(druid: repository_object.external_identifier, version: (migrated || original)&.dig('version'),
                 status:, message:, original_valid:, original:, migrated:)
    end
  end
end
