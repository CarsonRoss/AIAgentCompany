class User < ApplicationRecord
  belongs_to :organization

  enum :role, { user: 0, admin: 1, super_admin: 2 }

  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable
end
