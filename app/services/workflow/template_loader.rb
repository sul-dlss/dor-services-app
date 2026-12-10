# frozen_string_literal: true

module Workflow
  # Loading workflow templates
  class TemplateLoader
    WORKFLOWS_DIR = Rails.root.join('config/workflows').freeze
    SCHEMA_FILENAME = 'workflow_template.schema.json'

    # Loads a workflow template from file
    # @param [String] workflow_name name/id of workflow, e.g., accessionWF
    # @return [Hash or nil] the workflow template or nil if not found
    def self.load(workflow_name)
      new(workflow_name).load
    end

    # Only these files are ever read, so a workflow name can't reach outside the workflows directory.
    # @return [Array<String>] the filepaths of all workflow templates (excluding the schema)
    def self.template_filepaths
      @template_filepaths ||= Dir.glob("#{WORKFLOWS_DIR}/*.json")
                                 .reject { |filepath| File.basename(filepath) == SCHEMA_FILENAME }
                                 .freeze
    end

    @cache = {}
    class << self
      attr_reader :cache
    end

    # @param [String] workflow_name name/id of workflow, e.g., accessionWF
    def initialize(workflow_name)
      @workflow_name = workflow_name
      self.class.cache[workflow_name] ||= read
    end

    # @return [String] the filepath of the workflow file
    def workflow_filepath
      @workflow_filepath ||= "#{WORKFLOWS_DIR}/#{workflow_name}.json"
    end

    # @return [boolean] true if the workflow file is found
    def exists?
      self.class.cache[workflow_name].present?
    end

    # @return [Hash or nil] contents of the workflow file or nil if not found
    def load
      self.class.cache[workflow_name]
    end

    attr_reader :workflow_name

    private

    def read
      return unless self.class.template_filepaths.include?(workflow_filepath)

      JSON.parse(File.read(workflow_filepath))
    end
  end
end
