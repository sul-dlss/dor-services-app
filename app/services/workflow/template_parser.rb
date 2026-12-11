# frozen_string_literal: true

module Workflow
  # Parsing workflow template
  class TemplateParser
    attr_reader :template

    # status is nil when the process starts as waiting.
    Process = Struct.new(:name, :label, :prerequisites, :lifecycle, :status, :skip_queue)

    # @param [Hash] template workflow template, as loaded by Workflow::TemplateLoader
    def initialize(template)
      @template = template
    end

    # @return [String] the workflow name
    def name
      template.fetch('name')
    end

    # @return [Array<Process>]
    def processes
      template.fetch('processes').map { |process| build_process(process) }
    end

    private

    def build_process(process)
      Process.new(
        name: process.fetch('name'),
        label: process.fetch('label'),
        prerequisites: process.fetch('prerequisites', []),
        lifecycle: process['lifecycle'],
        status: process['status'],
        skip_queue: process.fetch('skipQueue', false)
      )
    end
  end
end
