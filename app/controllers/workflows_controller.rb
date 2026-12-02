# frozen_string_literal: true

# Controller for workflow lifecycles
class WorkflowsController < WorkflowApplicationController
  before_action :validate_from_openapi, only: :batch_errors

  rescue_from(JSONSchemer::Rails::RequestValidationError) do |e|
    json_api_error(status: :bad_request, message: e.message)
  end

  def index
    render xml: Workflow::Service.workflows_xml(druid:)
  end

  def show
    render xml: Workflow::Service.workflow(druid:, workflow_name:).xml
  end

  def create
    Workflow::Service.create(druid:, workflow_name:,
                             version: params[:version].to_i,
                             context: params[:context]&.to_unsafe_hash,
                             lane_id: LaneSupport.lane_for(params['lane-id']))

    head :created
  end

  def skip_all
    Workflow::Service.skip_all(druid:, workflow_name:, note: params[:note])

    head :no_content
  end

  def batch_errors
    druids = params.expect(externalIdentifiers: [])
    render json: Workflow::ErrorsBatchService.call(druids:)
  end

  private

  def druid
    params[:object_id]
  end

  def workflow_name
    params[:id]
  end
end
