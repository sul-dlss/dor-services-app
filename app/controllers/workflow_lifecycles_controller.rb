# frozen_string_literal: true

# Controller for workflow lifecycles
class WorkflowLifecyclesController < WorkflowApplicationController
  # XML is the default (any Accept other than application/json) until all consumers request JSON.
  # format.any must come first so that */* also gets XML; it needs an explicit content type,
  # otherwise the response is labeled with the negotiated */*.
  def index
    respond_to do |format|
      format.any { render xml: Workflow::LifecycleService.lifecycle_xml(**lifecycle_params), content_type: 'application/xml' }
      format.json { render json: Workflow::LifecycleService.lifecycle_json(**lifecycle_params) }
    end
  end

  private

  def lifecycle_params
    { druid: params[:object_id], version: params[:version]&.to_i }
  end
end
