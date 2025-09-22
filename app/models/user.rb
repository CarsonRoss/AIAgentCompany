class User < ApplicationRecord
  belongs_to :organization
  has_many :agent_requests, dependent: :nullify
  has_many :agents, dependent: :nullify

  enum :role, { user: 0, admin: 1, super_admin: 2 }

  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable
end
