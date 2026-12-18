# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Workflow::ProcessResponse do
  subject(:process_response) { described_class.new(step:) }

  describe '#as_json' do
    subject(:json) { process_response.as_json }

    context 'when the step is completed and has a version context' do
      let(:step) do
        build(:workflow_step, :completed,
              druid: 'druid:bb123bc1234',
              process: 'start-accession',
              version: 2,
              lifecycle: 'submitted',
              elapsed: BigDecimal('0.509'),
              attempts: 1,
              active_version: true,
              completed_at: Time.zone.parse('2025-07-22T21:35:36Z'),
              updated_at: Time.zone.parse('2025-07-23T10:00:00Z'),
              version_context: build(:version_context, druid: 'druid:bb123bc1234', version: 2,
                                                       values: { requireOCR: true }))
      end

      it 'returns the process with camelCase keys and typed values' do
        expect(json).to eq(
          'name' => 'start-accession',
          'version' => 2,
          'status' => 'completed',
          'laneId' => 'default',
          'elapsed' => 0.509,
          'attempts' => 1,
          'datetime' => '2025-07-22T21:35:36+00:00',
          'lifecycle' => 'submitted',
          'note' => nil,
          'activeVersion' => true,
          'context' => { 'requireOCR' => true },
          'errorMessage' => nil
        )
      end
    end

    context 'when the step errored and has no version context' do
      let(:step) do
        build(:workflow_step, :error,
              process: 'shelve',
              elapsed: nil,
              note: 'retry later',
              updated_at: Time.zone.parse('2025-07-23T10:00:00Z'),
              completed_at: Time.zone.parse('2025-07-22T21:35:36Z'))
      end

      it 'returns the error message, null context and elapsed, and the updated_at datetime' do
        expect(json).to include(
          'status' => 'error',
          'errorMessage' => 'Something went wrong',
          'note' => 'retry later',
          'context' => nil,
          'elapsed' => nil,
          'activeVersion' => false,
          'datetime' => '2025-07-23T10:00:00+00:00'
        )
      end
    end
  end
end
