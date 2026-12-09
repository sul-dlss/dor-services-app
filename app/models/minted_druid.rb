# frozen_string_literal: true

# A druid that has been minted. A minted druid is never minted again.
class MintedDruid < ApplicationRecord
  self.primary_key = 'druid'

  # @param druid [String] druid with the druid: prefix
  # @return [String, nil] the druid, or nil if it was already minted
  def self.record(druid)
    insert({ druid: }, returning: :druid).rows.dig(0, 0) # rubocop:disable Rails/SkipsModelValidations
  end
end
