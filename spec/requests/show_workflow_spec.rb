# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Show workflow' do
  let(:druid) { 'druid:mw971zk1113' }

  let(:workflow) { instance_double(Dor::Services::Response::Workflow, xml: ng_xml) }
  let(:ng_xml) { Nokogiri::XML(xml) }
  let(:xml) do
    <<~XML
      <workflow repository="dor" objectId="druid:mw971zk1113" id="accessionWF">
        <process laneId="default" lifecycle="submitted" elapsed="0.0" attempts="1" datetime="2013-02-18T15:08:10-0800" status="completed" name="start-accession"/>
      </workflow>
    XML
  end

  before do
    allow(Workflow::Service).to receive(:workflow).and_return(workflow)
  end

  context 'when successful' do
    it 'returns the workflow XML' do
      get "/v1/objects/#{druid}/workflows/accessionWF",
          headers: { 'Authorization' => "Bearer #{jwt}" }
      expect(response).to be_successful
      expect(response.media_type).to eq 'application/xml'
      expect(Nokogiri::XML(response.parsed_body).to_s).to match(ng_xml.to_s)
      expect(Workflow::Service).to have_received(:workflow).with(druid:, workflow_name: 'accessionWF')
    end
  end

  context 'when any format is accepted' do
    it 'returns the workflow XML' do
      get "/v1/objects/#{druid}/workflows/accessionWF",
          headers: { 'Authorization' => "Bearer #{jwt}", 'Accept' => '*/*' }
      expect(response).to be_successful
      expect(response.media_type).to eq 'application/xml'
    end
  end

  context 'when JSON is requested' do
    let(:json) do
      { 'workflowName' => 'accessionWF', 'druid' => druid,
        'processes' => [{ 'name' => 'start-accession', 'status' => 'completed' }] }
    end

    before do
      allow(Workflow::Service).to receive(:workflow_json).and_return(json)
    end

    it 'returns the workflow JSON' do
      get "/v1/objects/#{druid}/workflows/accessionWF",
          headers: { 'Authorization' => "Bearer #{jwt}", 'Accept' => 'application/json' }
      expect(response).to be_successful
      expect(response.media_type).to eq 'application/json'
      expect(response.parsed_body).to eq json
      expect(Workflow::Service).to have_received(:workflow_json).with(druid:, workflow_name: 'accessionWF')
      expect(Workflow::Service).not_to have_received(:workflow)
    end

    context 'when the Accept header also has other types and a wildcard' do
      it 'returns the workflow JSON' do
        get "/v1/objects/#{druid}/workflows/accessionWF",
            headers: { 'Authorization' => "Bearer #{jwt}", 'Accept' => 'application/json, text/plain, */*' }
        expect(response.media_type).to eq 'application/json'
        expect(response.parsed_body).to eq json
      end
    end
  end

  context 'when the druid is not found' do
    before do
      allow(Workflow::Service).to receive(:workflow)
        .and_raise(Workflow::Service::NotFoundException.new('HTTP status 404 Not Found'))
    end

    it 'returns a 404 error' do
      get "/v1/objects/#{druid}/workflows/accessionWF",
          headers: { 'Authorization' => "Bearer #{jwt}" }
      expect(response).to have_http_status(:not_found)
    end
  end

  context 'when some other HTTP error' do
    before do
      allow(Workflow::Service).to receive(:workflow)
        .and_raise(Workflow::Service::Exception.new(status: 400))
    end

    it 'returns an HTTP error' do
      get "/v1/objects/#{druid}/workflows/accessionWF",
          headers: { 'Authorization' => "Bearer #{jwt}" }
      expect(response).to have_http_status(:bad_request)
    end
  end

  context 'when some other error' do
    before do
      allow(Workflow::Service).to receive(:workflow)
        .and_raise(Workflow::Service::Exception.new('Faraday connection error'))
    end

    it 'returns an 500 error' do
      get "/v1/objects/#{druid}/workflows/accessionWF",
          headers: { 'Authorization' => "Bearer #{jwt}" }
      expect(response).to have_http_status(:error)
    end
  end
end
