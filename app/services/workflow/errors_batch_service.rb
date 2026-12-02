# frozen_string_literal: true

module Workflow
  # Finds the current errors (Processes in error in the latest version of their workflow) for a batch of objects.
  class ErrorsBatchService
    def self.call(...)
      new(...).call
    end

    # @param druids [Array<String>]
    def initialize(druids:)
      @druids = druids
    end

    # @return [Hash<String, Array<Hash>>] map of each requested druid to its current errors
    def call
      errors_by_druid = steps.group_by(&:druid)
      druids.index_with { |druid| Array(errors_by_druid[druid]).map { |step| error_for(step) } }
    end

    private

    attr_reader :druids

    def steps
      WorkflowStep.where(druid: druids, active_version: true, status: 'error').order(:workflow, :process)
    end

    def error_for(step)
      {
        workflowName: step.workflow,
        process: step.process,
        version: step.version,
        datetime: step.updated_at.to_time.iso8601
      }.tap do |error|
        error[:errorMessage] = step.error_msg if step.error_msg
      end
    end
  end
end
