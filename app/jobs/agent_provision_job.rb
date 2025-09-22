class AgentProvisionJob < ApplicationJob
  queue_as :default

  def perform(agent_request_id)
    agent_request = AgentRequest.find(agent_request_id)
    agent_request.update!(status: :provisioning)

    result = AgentProvisionerService.new(agent_request: agent_request).perform

    if result.success?
      agent_request.update!(status: :deployed)
    else
      agent_request.update!(status: :failed)
      Rails.logger.error("AgentProvisionJob failed for request #{agent_request.id}: #{result.error_message}")
      raise StandardError, result.error_message
    end
  end
end


