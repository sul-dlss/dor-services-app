# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Workflow::TemplateLoader do
  let(:loader) { described_class.new(workflow_name) }

  let(:workflow_name) { 'assemblyWF' }

  describe '.workflow_names' do
    it 'lists every template in config/workflows' do
      expect(described_class.workflow_names)
        .to match_array(Rails.root.glob('config/workflows/*.json').map { |path| path.basename('.json').to_s })
    end
  end

  describe '.templates' do
    it 'is loaded once and frozen' do
      expect(described_class.templates).to be_frozen
      expect(described_class.templates.fetch(workflow_name)).to be_frozen
      expect(described_class.templates).to equal(described_class.templates)
    end
  end

  describe '#exists?' do
    context 'when the template exists' do
      it 'returns true' do
        expect(loader.exists?).to be true
      end
    end

    context 'when the template does not exist' do
      let(:workflow_name) { 'xassemblyWF' }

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
    context 'when the template exists' do
      it 'returns the parsed template without reading the file' do
        allow(File).to receive(:read).and_call_original
        expect(loader.load).to include('name' => workflow_name, 'processes' => an_instance_of(Array))
        expect(described_class.load(workflow_name)).to equal(loader.load)
        expect(File).not_to have_received(:read)
      end
    end

    context 'when the template does not exist' do
      let(:workflow_name) { 'xassemblyWF' }

      it 'returns nil' do
        expect(loader.load).to be_nil
      end
    end
  end
end
