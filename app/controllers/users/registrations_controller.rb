class Users::RegistrationsController < Devise::RegistrationsController
  def create
    ActiveRecord::Base.transaction do
      org_name = sign_up_params.delete(:organization_name)
      organization = Organization.create!(name: org_name.presence || "New Organization")

      build_resource(sign_up_params.merge(organization: organization))
      resource.save!
      sign_up(resource_name, resource)
    end

    render json: { status: "ok" }
  rescue ActiveRecord::RecordInvalid => e
    clean_up_passwords resource if defined?(resource)
    render json: { error: e.message }, status: :unprocessable_entity
  end
end

class Users::RegistrationsController < Devise::RegistrationsController
  def create
    build_resource(sign_up_params)

    ActiveRecord::Base.transaction do
      if params[:organization_name].present?
        org = Organization.create!(name: params[:organization_name])
        resource.organization = org
        resource.role = "owner"
      end

      resource.save!
    end

    yield resource if block_given?
    if resource.persisted?
      sign_up(resource_name, resource)
      render json: { success: true, user: resource.as_json(only: [ :id, :email ]) }
    else
      render json: { errors: resource.errors.full_messages }, status: :unprocessable_entity
    end
  rescue ActiveRecord::RecordInvalid => e
    render json: { errors: e.record.errors.full_messages }, status: :unprocessable_entity
  end

  private

  def sign_up_params
    params.require(:user).permit(:email, :password, :password_confirmation)
  end
end
