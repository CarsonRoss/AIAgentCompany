# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.0].define(version: 2025_09_22_025032) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "agent_requests", force: :cascade do |t|
    t.bigint "organization_id", null: false
    t.bigint "user_id", null: false
    t.string "title"
    t.text "agent_goal"
    t.text "description"
    t.string "integration_type"
    t.jsonb "sample_data"
    t.jsonb "config"
    t.integer "status", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "business_name"
    t.index ["organization_id"], name: "index_agent_requests_on_organization_id"
    t.index ["user_id"], name: "index_agent_requests_on_user_id"
  end

  create_table "agent_versions", force: :cascade do |t|
    t.bigint "agent_id", null: false
    t.integer "version_number", default: 1, null: false
    t.jsonb "config_snapshot"
    t.jsonb "validator_report"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["agent_id"], name: "index_agent_versions_on_agent_id"
  end

  create_table "agents", force: :cascade do |t|
    t.bigint "organization_id", null: false
    t.bigint "user_id", null: false
    t.string "name"
    t.text "description"
    t.jsonb "config"
    t.integer "status", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["organization_id"], name: "index_agents_on_organization_id"
    t.index ["user_id"], name: "index_agents_on_user_id"
  end

  create_table "api_keys", force: :cascade do |t|
    t.bigint "organization_id", null: false
    t.string "name"
    t.string "token_digest", null: false
    t.string "scopes"
    t.datetime "revoked_at"
    t.datetime "last_used_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["organization_id"], name: "index_api_keys_on_organization_id"
    t.index ["token_digest"], name: "index_api_keys_on_token_digest", unique: true
  end

  create_table "api_usage_logs", force: :cascade do |t|
    t.bigint "api_key_id", null: false
    t.bigint "organization_id", null: false
    t.string "request_method", null: false
    t.string "request_path", null: false
    t.string "response_status", null: false
    t.integer "response_time_ms"
    t.string "user_agent"
    t.string "ip_address"
    t.text "request_params"
    t.text "response_body_preview"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["api_key_id", "created_at"], name: "index_api_usage_logs_on_api_key_id_and_created_at"
    t.index ["api_key_id"], name: "index_api_usage_logs_on_api_key_id"
    t.index ["created_at"], name: "index_api_usage_logs_on_created_at"
    t.index ["organization_id", "created_at"], name: "index_api_usage_logs_on_organization_id_and_created_at"
    t.index ["organization_id"], name: "index_api_usage_logs_on_organization_id"
  end

  create_table "organizations", force: :cascade do |t|
    t.string "name", null: false
    t.string "plan"
    t.text "settings"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "organization_id"
    t.integer "role", default: 0, null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["organization_id"], name: "index_users_on_organization_id"
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "agent_requests", "organizations"
  add_foreign_key "agent_requests", "users"
  add_foreign_key "agent_versions", "agents"
  add_foreign_key "agents", "organizations"
  add_foreign_key "agents", "users"
  add_foreign_key "api_keys", "organizations"
  add_foreign_key "api_usage_logs", "api_keys"
  add_foreign_key "api_usage_logs", "organizations"
  add_foreign_key "users", "organizations"
end
