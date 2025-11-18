ActiveRecord::Schema[7.1].define(version: 20250401102733) do
  create_table "departments", force: :cascade do |t|
    t.string   "name"
    t.integer  "department_head_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["department_head_id"], name: "index_departments_on_department_head_id"
  end

  create_table "employees", force: :cascade do |t|
    t.string   "first_name"
    t.string   "last_name"
    t.string   "email"
    t.string   "position"
    t.bigint   "department_id"
    t.datetime "last_modified_at"
    t.string   "cache_key"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["department_id"], name: "index_employees_on_department_id"
    t.index ["email"], name: "index_employees_on_email", unique: true
    t.index ["last_name", "first_name"], name: "index_employees_on_full_name"
  end

  create_table "goals", force: :cascade do |t|
    t.bigint   "employee_id"
    t.string   "title"
    t.text     "description"
    t.integer  "status", default: 0
    t.date     "due_date"
    t.datetime "deleted_at"
    t.integer  "priority"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["employee_id"], name: "index_goals_on_employee_id"
    t.index ["deleted_at"], name: "index_goals_on_deleted_at"
  end

  create_table "competencies", force: :cascade do |t|
    t.bigint   "employee_id"
    t.string   "name"
    t.integer  "level", default: 0
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["employee_id"], name: "index_competencies_on_employee_id"
  end

  create_table "reviews", force: :cascade do |t|
    t.bigint   "employee_id"
    t.bigint   "initiator_id"
    t.string   "status"
    t.string   "workflow_token"
    t.string   "external_reference"
    t.jsonb    "metadata", default: {}
    t.string   "summary"
    t.uuid     "event_uuid"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false

    t.index ["employee_id"],       name: "index_reviews_on_employee_id"
    t.index ["initiator_id"],      name: "index_reviews_on_initiator_id"
    t.index ["event_uuid"],        name: "index_reviews_on_event_uuid", unique: true
    t.index ["workflow_token"],    name: "index_reviews_on_workflow_token"
  end

  create_table "review_steps", force: :cascade do |t|
    t.bigint   "review_id"
    t.integer  "step_number"
    t.string   "name"
    t.string   "status", default: "waiting"
    t.text     "comment"
    t.datetime "completed_at"
    t.jsonb    "payload", default: {}
    t.integer  "sort_order"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false

    t.index ["review_id"], name: "index_review_steps_on_review_id"
  end

  create_table "review_templates", force: :cascade do |t|
    t.string   "title"
    t.boolean  "active", default: false
    t.jsonb    "json_schema", default: {}
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "review_template_steps", force: :cascade do |t|
    t.bigint   "review_template_id"
    t.integer  "position"
    t.string   "name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["review_template_id"], name: "idx_template_steps_on_template_id"
  end

  create_table "review_assignments", force: :cascade do |t|
    t.bigint   "review_id"
    t.bigint   "employee_id"
    t.string   "role"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["review_id"], name: "index_review_assignments_on_review_id"
    t.index ["employee_id"], name: "index_review_assignments_on_employee_id"
  end

  create_table "audit_logs", force: :cascade do |t|
    t.string   "entity_type"
    t.bigint   "entity_id"
    t.string   "action"
    t.jsonb    "changeset", default: {}
    t.bigint   "initiator_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["entity_type", "entity_id"], name: "index_audit_logs_on_entity"
  end

  create_table "analytics_snapshots", force: :cascade do |t|
    t.string   "kind"
    t.jsonb    "data", default: {}
    t.datetime "collected_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["kind"], name: "index_analytics_snapshots_on_kind"
  end

  create_table "integration_events", force: :cascade do |t|
    t.string   "event_type"
    t.jsonb    "payload",      default: {}
    t.integer  "retry_count",  default: 0
    t.string   "status",       default: "pending"
    t.datetime "created_at",   null: false
    t.datetime "updated_at",   null: false
    t.index ["event_type"], name: "index_integration_events_on_event_type"
  end

  create_table "notification_preferences", force: :cascade do |t|
    t.bigint   "employee_id"
    t.boolean  "email_enabled", default: true
    t.boolean  "sms_enabled",   default: false
    t.boolean  "push_enabled",  default: true
    t.datetime "created_at",    null: false
    t.datetime "updated_at",    null: false
    t.index ["employee_id"], name: "index_notification_preferences_on_employee_id"
  end

  create_table "employee_tags", force: :cascade do |t|
    t.string   "name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "employee_taggings", force: :cascade do |t|
    t.bigint   "employee_id"
    t.bigint   "employee_tag_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["employee_id"],     name: "index_employee_taggings_on_employee_id"
    t.index ["employee_tag_id"], name: "index_employee_taggings_on_employee_tag_id"
  end

end
