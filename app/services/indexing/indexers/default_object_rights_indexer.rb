# frozen_string_literal: true

module Indexing
  module Indexers
    # Indexes the default object rights
    class DefaultObjectRightsIndexer
      attr_reader :cocina

      def initialize(cocina:, **)
        @cocina = cocina
      end

      # @return [Hash] the partial solr document for defaultObjectRights
      def to_solr
        return {} unless cocina.administrative.accessTemplate

        {
          'use_statement_ssim' => use_statement,
          'copyright_ssim' => copyright,
          # Access-related text for keyword search, from both the default access (copyright and use statements)
          # and the descriptive access (description.access). Unstemmed for precision, stemmed for recall.
          'access_text_unstemmed_im' => access_search_text, # unstemmed for precision (e.g., emails, URLs)
          'access_tenim' => access_search_text, # English-stemmed for recall
          'rights_descriptions_ssimdv' => 'dark',
          'default_rights_descriptions_ssim' => Cocina::Models::Builders::RightsDescriptionBuilder.build(cocina)
        }.compact
      end

      private

      def access_search_text
        @access_search_text ||= [
          copyright,
          use_statement,
          *Indexing::Builders::DescriptiveAccessSearchTextBuilder.build(cocina.description)
        ].compact_blank.uniq.presence
      end

      def use_statement
        cocina.administrative.accessTemplate.useAndReproductionStatement
      end

      def copyright
        cocina.administrative.accessTemplate.copyright
      end
    end
  end
end
