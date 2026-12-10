# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Workflow templates' do # rubocop:disable RSpec/DescribeClass
  def self.template_filepaths
    Rails.root.glob('config/workflows/*.json').map(&:to_s).sort
  end

  let(:schema_path) { Rails.root.join('config/workflow_template.schema.json') }
  let(:schema) { JSONSchemer.schema(schema_path) }

  it 'has a valid schema' do
    expect(JSONSchemer.valid_schema?(JSON.parse(schema_path.read))).to be true
  end

  it 'has templates' do
    expect(self.class.template_filepaths).not_to be_empty
  end

  template_filepaths.each do |filepath|
    describe File.basename(filepath) do
      let(:template) { JSON.parse(File.read(filepath)) }
      let(:process_names) { template['processes'].pluck('name') }

      it 'is valid against the schema' do
        expect(schema.validate(template).pluck('error')).to eq []
      end

      it 'has a name matching the file name' do
        expect(template['name']).to eq File.basename(filepath, '.json')
      end

      it 'has unique process names' do
        expect(process_names).to eq process_names.uniq
      end

      it 'has prerequisites that are processes in the template' do
        prerequisites = template['processes'].flat_map { |process| process.fetch('prerequisites', []) }
        expect(prerequisites - process_names).to eq []
      end
    end
  end
end
