# frozen_string_literal: true

module Workflow
  # Find the next steps in the workflow that are ready to be performed.
  class NextStepService
    include Singleton

    # @param [WorkflowStep] step
    def self.enqueue_next_steps(step:)
      instance.enqueue_next_steps(step:)
    end

    def initialize
      @workflows = {}
    end

    # @param [WorkflowStep] step
    # @return [ActiveRecord::Relation] a list of WorkflowSteps that have been enqueued
    def enqueue_next_steps(step:)
      next_steps = find_next(step:)

      # https://github.com/sul-dlss/argo/issues/3817
      # Theory is that many commits to solr are not being executed in the correct order, resulting in
      # older data being indexed last.  This is an attempt to force a delay when indexing the very
      # last step of the accessionWF.
      sleep 1 if last_accession_step?(step)

      # send message to RabbitMQ for accessioning complete/error steps, pre-assembly/H3 consume one or both to update UI
      Notifications::WorkflowStepUpdated.publish(step:) if step.status == 'error' || last_accession_step?(step)

      # Performing a synchronous reindex to avoid a large number of reindexing jobs being enqueued right after another.
      # This slows down the processing of workflow steps for the sake of less thrashing of reindexing jobs.
      reindex!(step: step)
      next_steps
    end

    private

    # @param [WorkflowStep] step
    # @return [ActiveRecord::Relation] a list of WorkflowSteps
    def find_next(step:) # rubocop:disable Metrics/AbcSize
      steps = Version.new(druid: step.druid, version: step.version).workflow_steps(step.workflow)

      completed_steps = steps.complete.pluck(:process)

      # Find workflow/version/steps and subtract what we've completed so far.
      todo = workflow(step.workflow).except(*completed_steps)

      # Now filter by the steps that we have the prerequisites done for:
      ready = todo.select { |_, process| (process.prerequisites - completed_steps).empty? && !process.skip_queue }.keys

      results = WorkflowStep.transaction do
        set = steps.waiting.lock.where(process: ready)
        results_before_update = set.to_a
        set.update_all(status: 'queued') # rubocop:disable Rails/SkipsModelValidations
        results_before_update
      end

      # We must not enqueue steps before the transaction completes, otherwise the workers
      # could start working on it and find it to still be "waiting".
      results.each { |next_step| QueueService.enqueue(next_step) }
    end

    def workflow(workflow)
      @workflows[workflow] ||= load_workflow(workflow)
    end

    # @return [Hash<Process>]
    def load_workflow(workflow)
      template = Workflow::TemplateLoader.load(workflow)
      raise "Workflow #{workflow} not found" if template.nil?

      parser = Workflow::TemplateParser.new(template)
      parser.processes.index_by(&:name)
    end

    def last_accession_step?(step)
      step.workflow == 'accessionWF' && step.process == 'end-accession' && step.status == 'completed'
    end

    def reindex!(step:)
      # Performing a synchronous reindex to avoid a large number of reindexing jobs being enqueued right after another.
      # This slows down the processing of workflow steps for the sake of less thrashing of reindexing jobs.
      Indexer.reindex_by_druid(druid: step.druid)
    rescue StandardError => e
      # Don't raise the error to avoid blocking the workflow.
      Honeybadger.notify(e, context: { druid: step.druid, workflow: step.workflow, process: step.process })
    end
  end
end
