# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Get current workflow errors for multiple objects' do
  let(:druid) { 'druid:bb123bc1234' }
  let(:unknown_druid) { 'druid:dd123ff4567' }
  let(:headers) { { 'Authorization' => "Bearer #{jwt}", 'Content-Type' => 'application/json' } }

  before do
    create(:workflow_step, :error, druid:, workflow: 'accessionWF', process: 'shelve', version: 2,
                                   active_version: true, error_msg: 'shelving failed')
  end

  it 'returns the current errors keyed by druid' do
    post '/v1/objects/workflows/errors', params: { externalIdentifiers: [druid, unknown_druid] }.to_json,
                                         headers: headers

    expect(response).to have_http_status :ok
    expect(response.parsed_body).to match(
      druid => [
        { 'workflowName' => 'accessionWF', 'process' => 'shelve', 'version' => 2,
          'errorMessage' => 'shelving failed', 'datetime' => kind_of(String) }
      ],
      unknown_druid => []
    )
  end

  context 'when a druid is malformed' do
    it 'returns a bad request error' do
      post '/v1/objects/workflows/errors', params: { externalIdentifiers: ['bad'] }.to_json, headers: headers

      expect(response).to have_http_status :bad_request
    end
  end

  context 'when externalIdentifiers is missing' do
    it 'returns a bad request error' do
      post '/v1/objects/workflows/errors', params: {}.to_json, headers: headers

      expect(response).to have_http_status :bad_request
    end
  end
end
