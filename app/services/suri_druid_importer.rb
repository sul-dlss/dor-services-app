# frozen_string_literal: true

# Imports druids minted by suri into MintedDruid, skipping any already present.
# Expects a CSV with identifier,created_at headers, e.g. from:
#   \copy (SELECT identifier, created_at FROM identifiers) TO 'suri.csv' WITH CSV HEADER
class SuriDruidImporter
  BATCH_SIZE = 10_000

  # @param path [String] path to the CSV
  # @return [Integer] number of druids added
  def self.import(path)
    CSV.foreach(path, headers: true).each_slice(BATCH_SIZE).sum do |rows|
      MintedDruid.insert_all(rows.map { |row| attributes_for(row) }, returning: :druid, record_timestamps: false).length # rubocop:disable Rails/SkipsModelValidations
    end
  end

  def self.attributes_for(row)
    druid = "druid:#{row.fetch('identifier').delete_prefix('druid:')}"
    raise ArgumentError, "Invalid druid: #{druid}" unless DruidTools::Druid.valid?(druid, true)

    { druid:, created_at: row.fetch('created_at') }
  end
  private_class_method :attributes_for
end
