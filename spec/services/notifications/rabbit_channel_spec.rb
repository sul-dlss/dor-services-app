# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Notifications::RabbitChannel do
  let(:bunny) { instance_double(Bunny::Session, start: true, create_channel: channel) }
  let(:channel) { instance_double(Bunny::Channel, topic:) }
  let(:topic) { instance_double(Bunny::Exchange) }

  before do
    allow(Socket).to receive(:gethostname).and_return('test-host')
    allow(Bunny).to receive(:new).and_return(bunny)
  end

  describe '#topic' do
    subject(:topic_result) { described_class.instance.topic('sdr.whatever') }

    it 'returns the topic and names the Bunny connection' do
      expect(topic_result).to eq topic
      expect(Bunny).to have_received(:new).with(
        hostname: Settings.rabbitmq.hostname,
        vhost: Settings.rabbitmq.vhost,
        username: Settings.rabbitmq.username,
        password: Settings.rabbitmq.password,
        connection_name: 'dor-services-app:notifications (test-host)'
      )
    end
  end
end
