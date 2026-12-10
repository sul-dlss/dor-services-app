# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Workflow::TemplateLoader do
  let(:loader) { described_class.new(workflow_name) }

  let(:workflow_name) { 'assemblyWF' }

  describe '.template_filepaths' do
    subject(:template_filepaths) { described_class.template_filepaths }

    it 'lists the JSON templates' do
      expect(template_filepaths).to include(Rails.root.join('config/workflows/assemblyWF.json').to_s)
      expect(template_filepaths).to all(end_with('.json'))
    end

    it 'excludes the schema' do
      expect(template_filepaths).not_to include(end_with(described_class::SCHEMA_FILENAME))
    end
  end

  describe '#workflow_filepath' do
    let(:workflow_filepath) { loader.workflow_filepath }

    it 'finds filepath' do
      expect(workflow_filepath).to eq(Rails.root.join("config/workflows/#{workflow_name}.json").to_s)
    end
  end

  describe '#exists?' do
    context 'when file exists' do
      it 'returns true' do
        expect(loader.exists?).to be true
      end
    end

    context 'when file does not exist' do
      let(:workflow_name) { 'xassemblyWF' }

      it 'returns false' do
        expect(loader.exists?).to be false
      end
    end

    context 'when the name is the schema' do
      let(:workflow_name) { 'workflow_template.schema' }

      it 'returns false' do
        expect(loader.exists?).to be false
      end
    end

    context 'when the name points outside the workflows directory' do
      # An existing JSON file, but not a workflow template.
      let(:workflow_name) { '../../spec/fixtures/workspace/dd/116/zh/0343/dd116zh0343/metadata/cocina' }

      it 'returns false' do
        expect(loader.exists?).to be false
      end
    end
  end

  describe '#load' do
    context 'when file exists' do
      it 'returns the parsed template' do
        expect(loader.load).to include('name' => workflow_name, 'processes' => an_instance_of(Array))
        # Loading again does not reread the file
        allow(File).to receive(:read).and_call_original
        expect(loader.load).to be_a(Hash)
        expect(described_class.load(workflow_name)).to be_a(Hash)
        expect(File).not_to have_received(:read)
      end
    end

    context 'when file does not exist' do
      let(:workflow_name) { 'xassemblyWF' }

      it 'returns nil' do
        expect(loader.load).to be_nil
      end
    end
  end
end
