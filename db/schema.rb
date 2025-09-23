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

ActiveRecord::Schema[8.0].define(version: 2025_09_23_002300) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"
  enable_extension "vector"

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

  create_table "chunks", force: :cascade do |t|
    t.bigint "document_id", null: false
    t.text "text", null: false
    t.string "chunk_hash", null: false
    t.integer "tokens"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["chunk_hash"], name: "index_chunks_on_chunk_hash", unique: true
    t.index ["document_id", "id"], name: "index_chunks_on_document_id_and_id"
    t.index ["document_id"], name: "index_chunks_on_document_id"
  end

  create_table "documents", force: :cascade do |t|
    t.bigint "knowledge_source_id", null: false
    t.string "filename", null: false
    t.string "content_type", null: false
    t.string "blob_ref", null: false
    t.integer "status", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["knowledge_source_id", "filename"], name: "index_documents_on_knowledge_source_id_and_filename"
    t.index ["knowledge_source_id"], name: "index_documents_on_knowledge_source_id"
    t.index ["status"], name: "index_documents_on_status"
  end

# Could not dump table "embeddings" because of following StandardError
#   Unknown type 'vector(1536)' for column 'embedding'


  create_table "knowledge_sources", force: :cascade do |t|
    t.bigint "organization_id", null: false
    t.bigint "agent_id", null: false
    t.string "source_type", null: false
    t.jsonb "metadata", default: {}
    t.integer "status", default: 0, null: false
    t.jsonb "ingestion_stats"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["agent_id"], name: "index_knowledge_sources_on_agent_id"
    t.index ["metadata"], name: "index_knowledge_sources_on_metadata", using: :gin
    t.index ["organization_id", "agent_id"], name: "index_knowledge_sources_on_organization_id_and_agent_id"
    t.index ["organization_id"], name: "index_knowledge_sources_on_organization_id"
    t.index ["source_type"], name: "index_knowledge_sources_on_source_type"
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
  add_foreign_key "chunks", "documents"
  add_foreign_key "documents", "knowledge_sources"
  add_foreign_key "embeddings", "chunks"
  add_foreign_key "knowledge_sources", "agents"
  add_foreign_key "knowledge_sources", "organizations"
  add_foreign_key "users", "organizations"
end
