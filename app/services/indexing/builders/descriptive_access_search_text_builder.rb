# frozen_string_literal: true

module Indexing
  module Builders
    # Extracts text for keyword search from an object's descriptive access (description.access),
    # including the access of each related resource.
    class DescriptiveAccessSearchTextBuilder
      ACCESS_KEYS = %i[
        url
        physicalLocation
        digitalLocation
        accessContact
        digitalRepository
        note
      ].freeze

      # Like AllSearchTextBuilder, collects only values, not displayLabel, type or URIs.
      VALUE_RECURSE_KEYS = %i[
        structuredValue
        parallelValue
        groupedValue
        note
      ].freeze

      # @param [Cocina::Models::Description, nil] cocina_description
      # @return [Array<String>] the text values, in order, without blanks
      def self.build(cocina_description)
        new(cocina_description).build
      end

      def initialize(cocina_description)
        @cocina_description = cocina_description
      end

      def build
        return [] unless cocina_description

        @text = []
        accesses.each do |access|
          ACCESS_KEYS.each do |key|
            Array(access.try(key)).each { |value| recurse(value) }
          end
        end
        text.compact_blank
      end

      private

      attr_reader :cocina_description, :text

      def accesses
        [
          cocina_description.access,
          *Array(cocina_description.relatedResource).map(&:access)
        ].compact
      end

      def recurse(value)
        text << value.value
        VALUE_RECURSE_KEYS.each do |key|
          Array(value.try(key)).each { |nested| recurse(nested) }
        end
      end
    end
  end
end
