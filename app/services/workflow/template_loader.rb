# frozen_string_literal: true

module Workflow
  # Looks up workflow templates, which config/initializers/workflow_templates.rb loads at boot.
  class TemplateLoader
    # @param [String] workflow_name name/id of workflow, e.g., accessionWF
    # @return [Hash or nil] the workflow template or nil if not found
    def self.load(workflow_name)
      new(workflow_name).load
    end

    # @return [Array<String>] the names of all workflow templates
    def self.workflow_names
      templates.keys
    end

    # @return [Hash<String, Hash>] all workflow templates (frozen), keyed by workflow name
    def self.templates
      Rails.application.config.x.workflow_templates
    end

    # @param [String] workflow_name name/id of workflow, e.g., accessionWF
    def initialize(workflow_name)
      @workflow_name = workflow_name
    end

    # @return [boolean] true if the workflow template is found
    def exists?
      load.present?
    end

    # @return [Hash or nil] the workflow template or nil if not found
    def load
      self.class.templates[workflow_name]
    end

    attr_reader :workflow_name
  end
end
