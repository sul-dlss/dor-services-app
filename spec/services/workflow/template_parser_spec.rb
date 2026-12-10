# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Workflow::TemplateParser do
  let(:wf_parser) { described_class.new(template) }

  let(:template) do
    {
      'name' => 'exampleWF',
      'processes' => [
        { 'name' => 'start', 'label' => 'Start', 'lifecycle' => 'submitted', 'status' => 'completed' },
        { 'name' => 'signal', 'label' => 'Signal', 'prerequisites' => ['start'], 'skipQueue' => true }
      ]
    }
  end

  describe '#name' do
    it 'returns the workflow name' do
      expect(wf_parser.name).to eq 'exampleWF'
    end
  end

  describe '#processes' do
    subject(:processes) { wf_parser.processes }

    it 'returns a process struct for each process' do
      expect(processes).to eq [
        Workflow::TemplateParser::Process.new(name: 'start', label: 'Start', prerequisites: [],
                                              lifecycle: 'submitted', status: 'completed', skip_queue: false),
        Workflow::TemplateParser::Process.new(name: 'signal', label: 'Signal', prerequisites: ['start'],
                                              lifecycle: nil, status: nil, skip_queue: true)
      ]
    end

    context 'with a loaded template' do
      let(:template) { Workflow::TemplateLoader.load('accessionWF') }

      it 'returns a list of process structs' do
        expect(processes.length).to eq ACCESSION_WF_STEP_COUNT
        expect(processes).to all(be_an_instance_of(Workflow::TemplateParser::Process))
      end
    end
  end
end
