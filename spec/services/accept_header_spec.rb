# frozen_string_literal: true

require 'rails_helper'

RSpec.describe AcceptHeader do
  describe '#prefers_json?' do
    subject { described_class.new(header).prefers_json? }

    {
      'application/json' => true,
      '  application/json ' => true,
      'application/json; charset=utf-8' => true,
      'text/x-json' => true,
      'application/json, text/plain, */*' => true,
      'application/json, application/xml' => true,
      'application/xml;q=0.5, application/json' => true,
      'application/json, garbage, */*' => true,
      'application/json, ;q=0, */*' => true,
      'application/json,,' => true,
      'application/json;q=abc' => true,
      nil => false,
      '' => false,
      '*/*' => false,
      'application/*' => false,
      'application/xml' => false,
      'text/xml' => false,
      'application/xml, application/json' => false,
      'application/json;q=0.5, application/xml' => false,
      'application/json;q=0, */*' => false,
      'application/json;Q=0, */*' => false,
      'application/json; q=0.0, */*' => false,
      ';q=0' => false,
      'garbage' => false,
      # q values outside the HTTP syntax (0 to 1, at most 3 decimal places) count as 1.0
      'application/xml, application/json;q=2' => false,
      'application/json;q=-1, application/xml' => true,
      'application/json;q=1e-1, application/xml' => true,
      'application/json;q=0.0001, application/xml' => true,
      'application/json;q=0.001, */*' => true,
      "application/json, \xFF" => true
    }.each do |accept, prefers_json|
      context "when the Accept header is #{accept.inspect}" do
        let(:header) { accept }

        it { is_expected.to be prefers_json }
      end
    end
  end
end
