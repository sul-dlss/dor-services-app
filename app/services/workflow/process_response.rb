# frozen_string_literal: true

module Workflow
  # Adapts a WorkflowStep to a Dor::Services::Response::Process
  class ProcessResponse
    def initialize(step:)
      @step = step
    end

    delegate :status, :elapsed, :attempts, :lifecycle, :note, :lane_id, :context, to: :step

    def name
      step.process
    end

    def datetime
      step.updated_at.to_time.iso8601
    end

    def error_message
      step.error_msg
    end

    def workflow_name
      step.workflow
    end

    def pid
      step.druid
    end

    def active_version?
      step.active_version
    end

    # JSON representation of the process; the successor to the process element in the workflow XML.
    # datetime matches the XML (completed_at for completed steps), so it can differ from #datetime.
    def as_json(*)
      {
        'name' => name,
        'version' => step.version,
        'status' => status,
        'laneId' => lane_id,
        'elapsed' => elapsed&.to_f,
        'attempts' => attempts,
        'datetime' => step.workflow_step_datetime,
        'lifecycle' => lifecycle,
        'note' => note,
        'activeVersion' => active_version?,
        'context' => context,
        'errorMessage' => error_message
      }
    end

    private

    attr_reader :step
  end
end
