# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'List workflow lifecycles' do
  let(:druid) { 'druid:gv054hp4128' }

  let(:ng_xml) { Nokogiri::XML(xml) }
  let(:xml) do
    <<~XML
      <?xml version="1.0" encoding="UTF-8"?>
        <lifecycle objectId="druid:gv054hp4128">
          <milestone date="2012-01-26T21:06:54-0800" version="2">published</milestone>
        </lifecycle>
      </xml>
    XML
  end
  #   '<?xml version="1.0" encoding="UTF-8"?><lifecycle objectId="druid:gv054hp4128"><milestone date="2012-01-26T21:06:54-0800" version="2">published</milestone></lifecycle>' # rubocop:disable Layout/LineLength
  # end

  let(:templates) { ['assemblyWF', 'registrationWF'] }

  before do
    allow(Workflow::LifecycleService).to receive(:lifecycle_xml).and_return(ng_xml)
  end

  context 'when no params are provided' do
    it 'returns the lifecycle XML' do
      get "/v1/objects/#{druid}/lifecycles",
          headers: { 'Authorization' => "Bearer #{jwt}" }
      expect(response).to be_successful
      expect(Nokogiri::XML(response.parsed_body).to_s).to match(ng_xml.to_s)
      expect(Workflow::LifecycleService).to have_received(:lifecycle_xml)
        .with(druid: druid, version: nil)
    end
  end

  context 'when any format is accepted' do
    it 'returns the lifecycle XML' do
      get "/v1/objects/#{druid}/lifecycles",
          headers: { 'Authorization' => "Bearer #{jwt}", 'Accept' => '*/*' }
      expect(response).to be_successful
      expect(response.media_type).to eq 'application/xml'
    end
  end

  context 'when JSON is requested' do
    let(:json) do
      { 'druid' => druid,
        'milestones' => [{ 'milestone' => 'published', 'at' => '2012-01-26T21:06:54-08:00', 'version' => 2 }] }
    end

    before do
      allow(Workflow::LifecycleService).to receive(:lifecycle_json).and_return(json)
    end

    it 'returns the lifecycle JSON' do
      get "/v1/objects/#{druid}/lifecycles",
          params: { version: '2' },
          headers: { 'Authorization' => "Bearer #{jwt}", 'Accept' => 'application/json' }
      expect(response).to be_successful
      expect(response.media_type).to eq 'application/json'
      expect(response.parsed_body).to eq json
      expect(Workflow::LifecycleService).to have_received(:lifecycle_json).with(druid:, version: 2)
      expect(Workflow::LifecycleService).not_to have_received(:lifecycle_xml)
    end

    context 'when the Accept header also has other types and a wildcard' do
      it 'returns the lifecycle JSON' do
        get "/v1/objects/#{druid}/lifecycles",
            headers: { 'Authorization' => "Bearer #{jwt}", 'Accept' => 'application/json, text/plain, */*' }
        expect(response.media_type).to eq 'application/json'
        expect(response.parsed_body).to eq json
      end
    end
  end

  context 'when params are provided' do
    it 'returns the lifecycle XML' do
      get "/v1/objects/#{druid}/lifecycles",
          params: { version: '2' },
          headers: { 'Authorization' => "Bearer #{jwt}" }
      expect(response).to be_successful
      expect(Nokogiri::XML(response.parsed_body).to_s).to match(ng_xml.to_s)
      expect(Workflow::LifecycleService).to have_received(:lifecycle_xml)
        .with(druid: druid, version: 2)
    end
  end
end
