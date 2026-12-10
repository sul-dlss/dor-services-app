# frozen_string_literal: true

module Workflow
  # Looks up workflow templates (config/workflows/*.json).
  class TemplateLoader
    # Templates change only with a deploy, so they're parsed once, when the class loads
    # (at boot in production, which eager loads). Keyed by workflow name (the file name without .json).
    TEMPLATES = Rails.root.glob('config/workflows/*.json').to_h do |path|
      [path.basename('.json').to_s, JSON.parse(path.read, freeze: true)]
    end.freeze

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
      TEMPLATES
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
