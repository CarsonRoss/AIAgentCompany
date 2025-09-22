class AgentProvisionerService
  # Return an object that responds to success? and error_message
  Result = Struct.new(:success?, :error_message, :agent)

  def initialize(agent_request:)
    @agent_request = agent_request
    @org = agent_request.organization
    @user = agent_request.user
  end

  def perform
    # 1) Build a default agent config (role_prompt template)
    config = build_initial_config

    # 2) Create or update Agent record
    agent = Agent.create!(
      organization: @org,
      user: @user,
      name: @agent_request.title,
      description: @agent_request.description,
      config: config,
      status: :created
    )

    # 3) Snapshot initial agent version
    AgentVersion.create!(agent: agent, version_number: 1, config_snapshot: config)

    # 4) Ingest uploads asynchronously (if any)
    if @agent_request.respond_to?(:uploads) && @agent_request.uploads.respond_to?(:attached?) && @agent_request.uploads.attached?
      @agent_request.uploads.each do |upload|
        DocumentIngestJob.perform_later(agent.id, upload.signed_id)
      end
    end

    # 5) Run smoke tests or sample queries (placeholder)
    # If failures, return Result.new(false, "Validation failed: ...")
    # For now, assume success
    Result.new(true, nil, agent)
  rescue => e
    Rails.logger.error("Provisioner error for AgentRequest #{@agent_request.id}: #{e.full_message}")
    Result.new(false, e.message, nil)
  end

  private

  def build_initial_config
    {
      role_prompt: "You are an assistant for #{@agent_request.title}. #{@agent_request.agent_goal}",
      allowed_tools: default_tools_for(@agent_request.integration_type),
      metadata: { requested_by: @user&.email || 'unknown' }
    }
  end

  def default_tools_for(integration_type)
    case integration_type
    when 'api' then ['http']
    when 'webhook' then ['http', 'scheduler']
    when 'database' then ['db_query']
    else ['http']
    end
  end
end
