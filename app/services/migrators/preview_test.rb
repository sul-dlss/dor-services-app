# frozen_string_literal: true

module Migrators
  # Test migrator for checking bin/export-migrated-cocina (Migrators::MigrationPreview) and downstream comparisons
  # (e.g., cocina_display) against real data. Never run it with bin/migrate-cocina except as a dry run.
  #
  # Objects are put into buckets by the last digit of the druid, so the expected result can be worked out from the
  # druid alone:
  #   0, 1    - appends " [migration test]" to the first title value      -> MIGRATED, title displays differently
  #   2, 3    - adds an abstract note                                      -> MIGRATED, abstract displays differently
  #   4       - adds a description adminMetadata note                      -> MIGRATED, not expected to display
  #   5       - adds an unknown property to description                    -> INVALID
  #   6       - raises an error                                            -> ERROR
  #   7, 8, 9 - no change                                                  -> UNCHANGED
  # Objects without a description (or, for bucket 0/1, without a title value) are not changed.
  class PreviewTest < Base
    TITLE_SUFFIX = ' [migration test]'
    NOTE_VALUE = 'Migration test note'
    ADMIN_NOTE_VALUE = 'Migration test admin note'

    def self.dryrun_only?
      true
    end

    def migrate
      description = model_hash['description']
      return model_hash if description.nil?

      case bucket
      when 0, 1 then append_title_suffix(description)
      when 2, 3 then add_abstract(description)
      when 4 then add_admin_note(description)
      when 5 then description['migrationTest'] = true
      when 6 then raise 'Migration test error'
      end

      model_hash
    end

    private

    def bucket
      model_hash['externalIdentifier'].to_s[-1].to_i
    end

    def append_title_suffix(description)
      title = Array(description['title']).first
      title['value'] += TITLE_SUFFIX if title&.dig('value').present?
    end

    def add_abstract(description)
      description['note'] = Array(description['note']) + [{ 'type' => 'abstract', 'value' => NOTE_VALUE }]
    end

    def add_admin_note(description)
      admin_metadata = description['adminMetadata'] ||= {}
      admin_metadata['note'] = Array(admin_metadata['note']) + [{ 'value' => ADMIN_NOTE_VALUE }]
    end
  end
end
