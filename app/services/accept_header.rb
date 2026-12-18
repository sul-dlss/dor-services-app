# frozen_string_literal: true

# Reads an HTTP Accept header to decide whether a client prefers JSON over XML.
#
# Rails' request.formats ignores Accept headers that combine types with */*
# (e.g., "application/json, text/plain, */*") and request.accepts raises on malformed
# ranges and drops quality values, so the header is parsed here. Parsing never raises:
# malformed or empty media ranges are ignored. (Rails itself may still respond 406 to a
# malformed header without */* before a controller action runs.)
class AcceptHeader
  MediaRange = Struct.new(:type, :quality)

  # An HTTP q value: 0 to 1 with at most three decimal places.
  QUALITY = /\A(?:0(?:\.\d{0,3})?|1(?:\.0{0,3})?)\z/

  # @param [String, nil] header the value of the Accept header
  def initialize(header)
    # Binary, so that bytes that are invalid in UTF-8 cannot raise while parsing.
    @header = header.to_s.b
  end

  # @return [Boolean] true if JSON is acceptable and ranked (by quality, then position) above XML
  def prefers_json?
    preferred = acceptable_types.find { |type| Mime[:json] == type || Mime[:xml] == type }
    Mime[:json] == preferred
  end

  private

  attr_reader :header

  # @return [Array<String>] types with a non-zero quality, most preferred first
  def acceptable_types
    media_ranges.reject { |range| range.quality.zero? }
                .sort_by.with_index { |range, position| [-range.quality, position] }
                .map(&:type)
  end

  def media_ranges
    header.split(',').filter_map do |media_range|
      type, *params = media_range.split(';').map { |part| part.strip.downcase }
      MediaRange.new(type, quality(params)) if type.present?
    end
  end

  # @param [Array<String>] params the downcased parameters of a media range
  # @return [Float] the q parameter, or 1.0 if it is absent or invalid
  def quality(params)
    value = params.find { |param| param.start_with?('q=') }&.delete_prefix('q=')
    return 1.0 unless value&.match?(QUALITY)

    Float(value)
  end
end
