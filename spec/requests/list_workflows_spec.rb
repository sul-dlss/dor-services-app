# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'List workflows' do
  let(:druid) { 'druid:gv054hp4128' }

  let(:ng_xml) { Nokogiri::XML(xml) }
  let(:xml) do
    <<~XML
      <workflows objectId="druid:mw971zk1113">
        <workflow repository="dor" objectId="druid:mw971zk1113" id="assemblyWF">
        </workflow>
        <workflow repository="dor" objectId="druid:mw971zk1113" id="sdrPreservationWF">
        </workflow>
      </workflows>
    XML
  end

  before do
    allow(Workflow::Service).to receive(:workflows_xml).and_return(ng_xml)
  end

  context 'when successful' do
    it 'returns the workflows XML' do
      get "/v1/objects/#{druid}/workflows",
          headers: { 'Authorization' => "Bearer #{jwt}" }
      expect(response).to be_successful
      expect(response.media_type).to eq 'application/xml'
      expect(Nokogiri::XML(response.parsed_body).to_s).to match(ng_xml.to_s)
      expect(Workflow::Service).to have_received(:workflows_xml).with(druid:)
    end
  end

  context 'when XML is requested' do
    it 'returns the workflows XML' do
      get "/v1/objects/#{druid}/workflows",
          headers: { 'Authorization' => "Bearer #{jwt}", 'Accept' => 'application/xml' }
      expect(response).to be_successful
      expect(response.media_type).to eq 'application/xml'
      expect(Workflow::Service).to have_received(:workflows_xml).with(druid:)
    end
  end

  context 'when any format is accepted' do
    it 'returns the workflows XML' do
      get "/v1/objects/#{druid}/workflows",
          headers: { 'Authorization' => "Bearer #{jwt}", 'Accept' => '*/*' }
      expect(response).to be_successful
      expect(response.media_type).to eq 'application/xml'
    end
  end

  context 'when JSON is requested' do
    let(:json) do
      { 'druid' => druid, 'workflows' => [{ 'workflowName' => 'assemblyWF', 'druid' => druid, 'processes' => [] }] }
    end

    before do
      allow(Workflow::Service).to receive(:workflows_json).and_return(json)
    end

    it 'returns the workflows JSON' do
      get "/v1/objects/#{druid}/workflows",
          headers: { 'Authorization' => "Bearer #{jwt}", 'Accept' => 'application/json' }
      expect(response).to be_successful
      expect(response.media_type).to eq 'application/json'
      expect(response.parsed_body).to eq json
      expect(Workflow::Service).to have_received(:workflows_json).with(druid:)
      expect(Workflow::Service).not_to have_received(:workflows_xml)
    end
  end

  context 'when JSON is requested alongside other types and a wildcard' do
    before do
      allow(Workflow::Service).to receive(:workflows_json).and_return({ 'druid' => druid, 'workflows' => [] })
    end

    it 'returns the workflows JSON' do
      get "/v1/objects/#{druid}/workflows",
          headers: { 'Authorization' => "Bearer #{jwt}", 'Accept' => 'application/json, text/plain, */*' }
      expect(response.media_type).to eq 'application/json'
      expect(Workflow::Service).to have_received(:workflows_json).with(druid:)
    end
  end

  context 'when JSON is requested with the .json format' do
    before do
      allow(Workflow::Service).to receive(:workflows_json).and_return({ 'druid' => druid, 'workflows' => [] })
    end

    it 'returns the workflows JSON' do
      get "/v1/objects/#{druid}/workflows.json",
          headers: { 'Authorization' => "Bearer #{jwt}" }
      expect(response.media_type).to eq 'application/json'
      expect(Workflow::Service).to have_received(:workflows_json).with(druid:)
    end
  end

  context 'when XML is preferred over JSON' do
    it 'returns the workflows XML' do
      get "/v1/objects/#{druid}/workflows",
          headers: { 'Authorization' => "Bearer #{jwt}", 'Accept' => 'application/json;q=0.5, application/xml' }
      expect(response.media_type).to eq 'application/xml'
      expect(Workflow::Service).to have_received(:workflows_xml).with(druid:)
    end
  end

  context 'when JSON is excluded with a quality of zero' do
    it 'returns the workflows XML' do
      get "/v1/objects/#{druid}/workflows",
          headers: { 'Authorization' => "Bearer #{jwt}", 'Accept' => 'application/json;q=0, */*' }
      expect(response.media_type).to eq 'application/xml'
      expect(Workflow::Service).to have_received(:workflows_xml).with(druid:)
    end
  end

  context 'when the Accept header has surrounding whitespace' do
    before do
      allow(Workflow::Service).to receive(:workflows_json).and_return({ 'druid' => druid, 'workflows' => [] })
    end

    it 'returns the workflows JSON' do
      get "/v1/objects/#{druid}/workflows",
          headers: { 'Authorization' => "Bearer #{jwt}", 'Accept' => '  application/json ' }
      expect(response.media_type).to eq 'application/json'
    end
  end

  context 'when the Accept header has malformed media ranges' do
    before do
      allow(Workflow::Service).to receive(:workflows_json).and_return({ 'druid' => druid, 'workflows' => [] })
    end

    it 'ignores them and returns the workflows JSON' do
      get "/v1/objects/#{druid}/workflows",
          headers: { 'Authorization' => "Bearer #{jwt}", 'Accept' => 'application/json, garbage, ;q=0, */*' }
      expect(response).to be_successful
      expect(response.media_type).to eq 'application/json'
    end
  end

  context 'when an unknown format is requested' do
    it 'returns the workflows XML' do
      get "/v1/objects/#{druid}/workflows.garbage",
          headers: { 'Authorization' => "Bearer #{jwt}" }
      expect(response).to be_successful
      expect(response.media_type).to eq 'application/xml'
    end
  end

  context 'when JSON is requested and the druid is not found' do
    before do
      allow(Workflow::Service).to receive(:workflows_json)
        .and_raise(Workflow::Service::NotFoundException)
    end

    it 'returns a 404 error' do
      get "/v1/objects/#{druid}/workflows",
          headers: { 'Authorization' => "Bearer #{jwt}", 'Accept' => 'application/json' }
      expect(response).to have_http_status(:not_found)
    end
  end

  context 'when the druid is not found' do
    before do
      allow(Workflow::Service).to receive(:workflows_xml)
        .and_raise(Workflow::Service::NotFoundException)
    end

    it 'returns a 404 error' do
      get "/v1/objects/#{druid}/workflows",
          headers: { 'Authorization' => "Bearer #{jwt}" }
      expect(response).to have_http_status(:not_found)
    end
  end

  context 'when some other HTTP error' do
    before do
      allow(Workflow::Service).to receive(:workflows_xml)
        .and_raise(Workflow::Service::Exception.new('HTTP status 400 Bad Request', status: 400))
    end

    it 'returns an HTTP error' do
      get "/v1/objects/#{druid}/workflows",
          headers: { 'Authorization' => "Bearer #{jwt}" }
      expect(response).to have_http_status(:bad_request)
    end
  end

  context 'when some other error' do
    before do
      allow(Workflow::Service).to receive(:workflows_xml)
        .and_raise(Workflow::Service::Exception.new('Faraday connection error'))
    end

    it 'returns an 500 error' do
      get "/v1/objects/#{druid}/workflows",
          headers: { 'Authorization' => "Bearer #{jwt}" }
      expect(response).to have_http_status(:error)
    end
  end
end
