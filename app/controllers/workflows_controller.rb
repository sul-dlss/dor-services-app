# frozen_string_literal: true

# Controller for workflows
class WorkflowsController < WorkflowApplicationController
  before_action :validate_from_openapi, only: :batch_errors

  rescue_from(JSONSchemer::Rails::RequestValidationError) do |e|
    json_api_error(status: :bad_request, message: e.message)
  end

  # XML is the default (any Accept other than application/json) until all consumers request JSON.
  # format.any must come first so that */* also gets XML; it needs an explicit content type,
  # otherwise the response is labeled with the negotiated */*.
  def index
    respond_to do |format|
      format.any { render xml: Workflow::Service.workflows_xml(druid:), content_type: 'application/xml' }
      format.json { render json: Workflow::Service.workflows_json(druid:) }
    end
  end

  # XML is the default; see #index.
  def show
    respond_to do |format|
      format.any { render xml: Workflow::Service.workflow(druid:, workflow_name:).xml, content_type: 'application/xml' }
      format.json { render json: Workflow::Service.workflow_json(druid:, workflow_name:) }
    end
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
