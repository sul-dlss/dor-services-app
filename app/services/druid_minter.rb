# frozen_string_literal: true

# Mints druids that have never been minted before.
class DruidMinter
  class Error < StandardError; end

  ALPHA = 'bcdfghjkmnpqrstvwxyz'.chars.freeze
  MAX_ATTEMPTS = 25

  # Commits on its own, so do not call inside a transaction that could roll back.
  # @return [String] druid with the druid: prefix
  def self.mint
    MAX_ATTEMPTS.times do
      druid = generate
      return druid if MintedDruid.record(druid)
    end
    raise Error, "Unable to mint an unused druid after #{MAX_ATTEMPTS} attempts"
  end

  # @return [String] a random druid, such as druid:bc123df4567
  def self.generate
    chars = Array.new(2) { letter } + Array.new(3) { digit } + Array.new(2) { letter } + Array.new(4) { digit }
    "druid:#{chars.join}"
  end

  def self.letter
    ALPHA[SecureRandom.random_number(ALPHA.length)]
  end

  def self.digit
    SecureRandom.random_number(10)
  end

  private_class_method :letter, :digit
end
