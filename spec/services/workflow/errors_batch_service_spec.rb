# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Workflow::ErrorsBatchService do
  subject(:errors) { described_class.call(druids:) }

  let(:druid) { 'druid:bb123bc1234' }
  let(:other_druid) { 'druid:bc123df4567' }
  let(:unknown_druid) { 'druid:dd123ff4567' }
  let(:druids) { [druid, other_druid, unknown_druid] }

  before do
    # Current errors, created out of order to test sorting
    create(:workflow_step, :error, druid:, workflow: 'accessionWF', process: 'shelve', version: 2,
                                   active_version: true, error_msg: 'shelving failed')
    create(:workflow_step, :error, druid:, workflow: 'accessionWF', process: 'publish', version: 2,
                                   active_version: true, error_msg: nil)
    create(:workflow_step, :error, druid:, workflow: 'assemblyWF', process: 'checksum-compute', version: 2,
                                   active_version: true, error_msg: 'checksum failed')
    # Error in an older version of the workflow
    create(:workflow_step, :error, druid:, workflow: 'accessionWF', process: 'shelve', version: 1,
                                   active_version: false)
    # Not an error
    create(:workflow_step, :completed, druid:, workflow: 'accessionWF', process: 'start-accession', version: 2,
                                       active_version: true)
    create(:workflow_step, :completed, druid: other_druid, active_version: true)
  end

  it 'returns the current errors for each requested druid, sorted by workflow and process' do
    expect(errors.keys).to eq druids
    expect(errors[druid]).to match [
      { workflowName: 'accessionWF', process: 'publish', version: 2, datetime: kind_of(String) },
      { workflowName: 'accessionWF', process: 'shelve', version: 2, datetime: kind_of(String),
        errorMessage: 'shelving failed' },
      { workflowName: 'assemblyWF', process: 'checksum-compute', version: 2, datetime: kind_of(String),
        errorMessage: 'checksum failed' }
    ]
    expect(errors[other_druid]).to eq []
    expect(errors[unknown_druid]).to eq []
  end

  it 'returns the datetime as ISO 8601' do
    expect(Time.iso8601(errors[druid].first[:datetime])).to be_within(1.minute).of(Time.zone.now)
  end
end
