# frozen_string_literal: true

# Controller for workflow lifecycles
class WorkflowLifecyclesController < WorkflowApplicationController
  def index
    if json_requested?
      render json: Workflow::LifecycleService.lifecycle_json(**lifecycle_params)
    else
      render xml: Workflow::LifecycleService.lifecycle_xml(**lifecycle_params)
    end
  end

  private

  def lifecycle_params
    { druid: params[:object_id], version: params[:version]&.to_i }
  end
end
