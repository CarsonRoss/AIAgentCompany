class AgentRequestsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_organization

  def index
    @agent_requests = if current_organization
      current_organization.agent_requests.order(created_at: :desc)
    else
      current_user.agent_requests.order(created_at: :desc)
    end
  end

  def new
    @agent_request = current_user.agent_requests.new
  end

  def create
    @agent_request = current_user.agent_requests.new(agent_request_params)
    @agent_request.organization = current_user.organization

    if @agent_request.save
      # attach any uploaded files (handled by form if ActiveStorage is enabled)
      @agent_request.enqueue_provision!
      redirect_to agent_requests_path, notice: "Agent request submitted — provisioning started."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show
    @agent_request = current_user.organization.agent_requests.find(params[:id])
  end

  private

  def set_organization
    @organization = current_user.organization
  end

  def current_organization
    @organization
  end

  def agent_request_params
    params.require(:agent_request).permit(:title, :agent_goal, :description, :integration_type, :sample_data, :config, uploads: [])
  end
end


