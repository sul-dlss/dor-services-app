# frozen_string_literal: true

# Builds a CocinaDisplay record from a cocina object, skipping structural metadata.
class CocinaDisplayRecordBuilder
  # @param cocina [Cocina::Models::DRO, Cocina::Models::Collection, Cocina::Models::AdminPolicy,
  #   Dor::Services::Client::InvalidCocina] (or the *WithMetadata variants)
  # @return [CocinaDisplay::CocinaRecord]
  def self.build(cocina)
    new(cocina).build
  end

  # cocina-display only considers a title primary if it is marked primary or is untyped,
  # so fall back to the first title (e.g., when the only title is uniform).
  # @param record [CocinaDisplay::CocinaRecord]
  # @return [CocinaDisplay::Titles::Title, nil]
  def self.title(record)
    record.primary_title || record.all_titles.first
  end

  # @return [String, nil] the display title, for use as a label
  def self.display_title(cocina)
    title(build(cocina))&.display_title
  end

  def initialize(cocina)
    @cocina = cocina
  end

  def build
    CocinaDisplay::CocinaRecord.new(cocina_hash_without_structural.with_indifferent_access)
  end

  private

  attr_reader :cocina

  # Converting the files in structural to a hash can be most of the work for an object with many files.
  # A version whose stored cocina is no longer valid is an InvalidCocina, a hash rather than a struct.
  def cocina_hash_without_structural
    return cocina.to_h.except(:structural) if cocina.is_a?(Dor::Services::Client::InvalidCocina)

    cocina.attributes.except(:structural).transform_values { |value| value.is_a?(Dry::Struct) ? value.to_h : value }
  end
end
