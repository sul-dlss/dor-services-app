# frozen_string_literal: true

# Base controller for workflow controllers
class WorkflowApplicationController < ApplicationController
  rescue_from Workflow::Service::NotFoundException, with: :resource_not_found

  rescue_from(Workflow::Service::Exception) do |e|
    json_api_error(status: e.status, message: e.message)
  end

  private

  # XML remains the default for workflow and lifecycle responses until all consumers request JSON.
  # JSON is served for a .json URL, or when the Accept header ranks application/json above XML.
  def json_requested?
    return params[:format] == 'json' if params[:format].present?

    AcceptHeader.new(request.headers['Accept']).prefers_json?
  end
end
