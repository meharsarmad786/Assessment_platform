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

ActiveRecord::Schema.define(version: 2025_08_18_201832) do

  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_stat_statements"
  enable_extension "plpgsql"

  create_table "action_plan_items", force: :cascade do |t|
    t.string "title", null: false
    t.integer "category", null: false
    t.integer "severity", null: false
    t.text "notes"
    t.bigint "organisation_id", null: false
    t.bigint "recommendation_id"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.datetime "due_date"
    t.boolean "completed", default: false
    t.bigint "created_by_id", null: false
    t.index ["created_by_id"], name: "index_action_plan_items_on_created_by_id"
    t.index ["organisation_id"], name: "index_action_plan_items_on_organisation_id"
    t.index ["recommendation_id"], name: "index_action_plan_items_on_recommendation_id"
  end

  create_table "action_text_rich_texts", force: :cascade do |t|
    t.string "name", null: false
    t.text "body"
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["record_type", "record_id", "name"], name: "index_action_text_rich_texts_uniqueness", unique: true
  end

  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum", null: false
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "active_surveys", force: :cascade do |t|
    t.bigint "survey_id", null: false
    t.integer "respondent_type", null: false
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["survey_id"], name: "index_active_surveys_on_survey_id"
  end

  create_table "admins", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.datetime "remember_created_at"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.integer "sign_in_count"
    t.datetime "current_sign_in_at"
    t.datetime "last_sign_in_at"
    t.string "current_sign_in_ip"
    t.string "last_sign_in_ip"
    t.string "otp_secret"
    t.integer "last_otp_at"
    t.index ["email"], name: "index_admins_on_email", unique: true
  end

  create_table "aggregated_answers", force: :cascade do |t|
    t.bigint "assessment_id", null: false
    t.bigint "question_id", null: false
    t.jsonb "answer_value_chosen_option"
    t.integer "gender"
    t.integer "religion"
    t.integer "num_of_responses"
    t.integer "sex"
    t.integer "ethnic_group"
    t.integer "sexuality"
    t.integer "parental_status"
    t.integer "disability"
    t.integer "belief_in_equal_opportunities"
    t.bigint "location_id"
    t.bigint "department_id"
    t.string "comments", array: true
    t.integer "disability_declared"
    t.integer "identifies_disability_as"
    t.integer "age"
    t.integer "single_parent"
    t.integer "pregnancy"
    t.integer "socio_economic_status"
    t.integer "age_group"
    t.integer "mental_health_experience"
    t.json "mental_health_conditions"
    t.integer "neurodiversity_experience"
    t.json "neurodiversity_conditions"
    t.integer "disability_experience"
    t.json "disability_conditions"
    t.integer "lived_care_experience"
    t.json "lived_care_types"
    t.integer "menopause_status"
    t.integer "menopause_support_needed"
    t.integer "pregnancy_status"
    t.json "caring_responsibilities"
    t.string "nationality"
    t.json "languages_spoken"
    t.integer "migration_background"
    t.integer "migration_type"
    t.integer "young_carer_status"
    t.integer "pronouns"
    t.json "ethnic_group_json"
    t.string "sex_not_listed_text"
    t.string "pronouns_other_text"
    t.string "ethnic_group_other_text"
    t.index ["assessment_id"], name: "index_aggregated_answers_on_assessment_id"
    t.index ["department_id"], name: "index_aggregated_answers_on_department_id"
    t.index ["location_id"], name: "index_aggregated_answers_on_location_id"
    t.index ["question_id"], name: "index_aggregated_answers_on_question_id"
  end

  create_table "answers", force: :cascade do |t|
    t.bigint "question_id", null: false
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.string "answer_value_type"
    t.integer "answer_value_id"
    t.bigint "submission_id", null: false
    t.text "comment"
    t.index ["answer_value_id", "answer_value_type"], name: "index_answers_on_answer_value_id_and_answer_value_type"
    t.index ["question_id", "submission_id"], name: "index_answers_on_question_id_and_submission_id", unique: true
    t.index ["question_id"], name: "index_answers_on_question_id"
    t.index ["submission_id"], name: "index_answers_on_submission_id"
  end

  create_table "assessment_surveys", force: :cascade do |t|
    t.bigint "assessment_id", null: false
    t.bigint "survey_id", null: false
    t.integer "respondent_type", null: false
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["assessment_id"], name: "index_assessment_surveys_on_assessment_id"
    t.index ["survey_id"], name: "index_assessment_surveys_on_survey_id"
  end

  create_table "assessment_transitions", force: :cascade do |t|
    t.string "to_state", null: false
    t.text "metadata", default: "{}"
    t.integer "sort_key", null: false
    t.integer "assessment_id", null: false
    t.boolean "most_recent", null: false
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["assessment_id", "most_recent"], name: "index_assessment_transitions_parent_most_recent", unique: true, where: "most_recent"
    t.index ["assessment_id", "sort_key"], name: "index_assessment_transitions_parent_sort", unique: true
  end

  create_table "assessments", force: :cascade do |t|
    t.bigint "organisation_id"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.integer "num_of_respondents"
    t.integer "gender_pay_gap"
    t.boolean "female_led"
    t.boolean "equal_leadership"
    t.boolean "equal_management"
    t.integer "mark"
    t.integer "num_of_schools"
    t.string "age_phase"
    t.integer "students_on_role"
    t.integer "full_time_staff"
    t.integer "part_time_staff"
    t.string "focusing_on_whole_setting"
    t.boolean "cluster_is_using_gec"
    t.boolean "existing_equalities_policy"
    t.bigint "country_id"
    t.datetime "student_survey_launched_at"
    t.datetime "student_survey_closed_at"
    t.datetime "student_survey_processed_at"
    t.index ["country_id"], name: "index_assessments_on_country_id"
    t.index ["organisation_id"], name: "index_assessments_on_organisation_id"
  end

  create_table "countries", force: :cascade do |t|
    t.string "name", null: false
    t.string "hidden_demographics", default: [], null: false, array: true
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.integer "position"
    t.index ["name"], name: "index_countries_on_name", unique: true
  end

  create_table "departments", force: :cascade do |t|
    t.string "name"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.bigint "assessment_id"
    t.index ["assessment_id"], name: "index_departments_on_assessment_id"
  end

  create_table "employees", force: :cascade do |t|
    t.bigint "organisation_id", null: false
    t.string "email", null: false
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.datetime "remember_created_at"
    t.string "remember_token", limit: 20
    t.index ["organisation_id", "email"], name: "index_employees_on_organisation_id_and_email", unique: true
    t.index ["organisation_id"], name: "index_employees_on_organisation_id"
  end

  create_table "likert_na_values", force: :cascade do |t|
    t.integer "chosen_option"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
  end

  create_table "likert_values", force: :cascade do |t|
    t.integer "chosen_option"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
  end

  create_table "locations", force: :cascade do |t|
    t.string "name"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.bigint "representative_id"
    t.string "temp_representative_name"
    t.string "temp_representative_email"
    t.bigint "assessment_id"
    t.bigint "country_id", null: false
    t.index ["assessment_id"], name: "index_locations_on_assessment_id"
    t.index ["country_id"], name: "index_locations_on_country_id"
    t.index ["representative_id"], name: "index_locations_on_representative_id"
  end

  create_table "nationalities", force: :cascade do |t|
    t.string "name", null: false
    t.string "code", null: false
    t.boolean "active", default: true
    t.integer "sort_order", default: 0
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["active"], name: "index_nationalities_on_active"
    t.index ["code"], name: "index_nationalities_on_code", unique: true
    t.index ["name"], name: "index_nationalities_on_name", unique: true
    t.index ["sort_order"], name: "index_nationalities_on_sort_order"
  end

  create_table "organisations", force: :cascade do |t|
    t.string "name"
    t.text "reason_for_signup"
    t.bigint "owner_id"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.boolean "has_locations", default: false
    t.boolean "has_departments"
    t.string "educational_setting_type"
    t.string "website"
    t.string "cluster_chain_or_mat"
    t.integer "student_body_makeup"
    t.string "permitted_domains", null: false
    t.datetime "membership_active_until"
    t.string "school_type"
    t.boolean "owner_is_senior"
    t.string "represented_organisation"
    t.datetime "student_surveys_enabled_at"
    t.string "wonde_id"
    t.boolean "wonde_enabled", default: false
    t.string "postcode"
    t.string "local_authority_code"
    t.index ["owner_id"], name: "index_organisations_on_owner_id"
  end

  create_table "progress_values", force: :cascade do |t|
    t.integer "chosen_option"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
  end

  create_table "questions", force: :cascade do |t|
    t.string "title", null: false
    t.integer "number", null: false
    t.bigint "section_id", null: false
    t.integer "response_type", null: false
    t.text "help"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.string "options", array: true
    t.boolean "important", default: false, null: false
    t.boolean "reverse_score", default: false, null: false
    t.string "resource_one"
    t.string "resource_two"
    t.string "resource_three"
    t.boolean "required", default: true, null: false
    t.integer "parent_question_id"
    t.boolean "has_comments", default: false, null: false
    t.bigint "old_question_id"
    t.index ["old_question_id"], name: "index_questions_on_old_question_id"
    t.index ["section_id"], name: "index_questions_on_section_id"
  end

  create_table "recommendations", force: :cascade do |t|
    t.bigint "question_id", null: false
    t.string "title", null: false
    t.integer "category", null: false
    t.integer "position", null: false
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["question_id"], name: "index_recommendations_on_question_id"
  end

  create_table "sections", force: :cascade do |t|
    t.integer "duration"
    t.integer "number", null: false
    t.text "title", null: false
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.string "lead", null: false
    t.bigint "survey_id", null: false
    t.index ["survey_id"], name: "index_sections_on_survey_id"
  end

  create_table "self_assessments", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["user_id"], name: "index_self_assessments_on_user_id"
  end

  create_table "sessions", force: :cascade do |t|
    t.string "session_id", null: false
    t.text "data"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["session_id"], name: "index_sessions_on_session_id", unique: true
    t.index ["updated_at"], name: "index_sessions_on_updated_at"
  end

  create_table "staff_surveys", force: :cascade do |t|
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.integer "employee_id"
    t.integer "sex"
    t.integer "gender"
    t.integer "sexuality"
    t.integer "religion"
    t.integer "parental_status"
    t.integer "disability"
    t.integer "belief_in_equal_opportunities"
    t.integer "ethnic_group"
    t.integer "disability_declared"
    t.integer "identifies_disability_as"
    t.integer "age"
    t.integer "single_parent"
    t.integer "pregnancy"
    t.integer "socio_economic_status"
    t.integer "mental_health_experience"
    t.json "mental_health_conditions"
    t.integer "neurodiversity_experience"
    t.json "neurodiversity_conditions"
    t.json "disability_conditions"
    t.integer "lived_care_experience"
    t.json "lived_care_types"
    t.integer "menopause_status"
    t.integer "menopause_support_needed"
    t.integer "pregnancy_status"
    t.json "caring_responsibilities"
    t.string "nationality"
    t.json "languages_spoken"
    t.integer "migration_background"
    t.integer "migration_type"
    t.string "sex_not_listed_text"
    t.index ["employee_id"], name: "index_staff_surveys_on_employee_id"
  end

  create_table "student_surveys", force: :cascade do |t|
    t.bigint "student_id"
    t.integer "sex"
    t.integer "ethnic_group"
    t.integer "identifies_disability_as"
    t.integer "religion"
    t.integer "age_group"
    t.integer "parental_status"
    t.integer "single_parent"
    t.integer "socio_economic_status"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.integer "mental_health_experience"
    t.integer "disability_experience"
    t.json "disability_conditions"
    t.integer "lived_care_experience"
    t.string "nationality"
    t.json "languages_spoken"
    t.integer "migration_background"
    t.integer "young_carer_status"
    t.json "mental_health_conditions"
    t.json "lived_care_types"
    t.string "sex_not_listed_text"
    t.string "pronouns_other_text"
    t.string "ethnic_group_other_text"
    t.integer "pronouns"
    t.json "caring_responsibilities"
    t.json "ethnic_group_json"
    t.integer "neurodiversity_experience"
    t.json "neurodiversity_conditions"
    t.string "caring_responsibilities_other_text"
    t.integer "migration_type"
    t.index ["student_id"], name: "index_student_surveys_on_student_id"
  end

  create_table "students", force: :cascade do |t|
    t.bigint "organisation_id", null: false
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["organisation_id"], name: "index_students_on_organisation_id"
  end

  create_table "submissions", force: :cascade do |t|
    t.datetime "submitted_at"
    t.integer "result_id"
    t.string "result_type", null: false
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.bigint "assessment_id", null: false
    t.bigint "location_id"
    t.bigint "department_id"
    t.index ["assessment_id"], name: "index_submissions_on_assessment_id"
    t.index ["department_id"], name: "index_submissions_on_department_id"
    t.index ["location_id"], name: "index_submissions_on_location_id"
    t.index ["result_id", "result_type"], name: "index_submissions_on_result_id_and_result_type"
  end

  create_table "surveys", force: :cascade do |t|
    t.string "name"
    t.boolean "draft", default: true, null: false
    t.integer "respondent_type", null: false
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
  end

  create_table "tick_values", force: :cascade do |t|
    t.jsonb "options"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.string "confirmation_token"
    t.datetime "confirmed_at"
    t.datetime "confirmation_sent_at"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.string "name"
    t.string "invitation_token"
    t.datetime "invitation_created_at"
    t.datetime "invitation_sent_at"
    t.datetime "invitation_accepted_at"
    t.integer "invitation_limit"
    t.string "invited_by_type"
    t.bigint "invited_by_id"
    t.integer "invitations_count", default: 0
    t.string "otp_secret"
    t.integer "last_otp_at"
    t.integer "sign_in_count"
    t.datetime "current_sign_in_at"
    t.datetime "last_sign_in_at"
    t.string "current_sign_in_ip"
    t.string "last_sign_in_ip"
    t.bigint "viewable_organisation_id"
    t.index ["confirmation_token"], name: "index_users_on_confirmation_token", unique: true
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["invitation_token"], name: "index_users_on_invitation_token", unique: true
    t.index ["invitations_count"], name: "index_users_on_invitations_count"
    t.index ["invited_by_id"], name: "index_users_on_invited_by_id"
    t.index ["invited_by_type", "invited_by_id"], name: "index_users_on_invited_by_type_and_invited_by_id"
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.index ["viewable_organisation_id"], name: "index_users_on_viewable_organisation_id"
  end

  add_foreign_key "action_plan_items", "organisations"
  add_foreign_key "action_plan_items", "recommendations"
  add_foreign_key "action_plan_items", "users", column: "created_by_id"
  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_surveys", "surveys"
  add_foreign_key "aggregated_answers", "assessments"
  add_foreign_key "aggregated_answers", "departments"
  add_foreign_key "aggregated_answers", "locations"
  add_foreign_key "aggregated_answers", "questions"
  add_foreign_key "answers", "questions"
  add_foreign_key "assessment_surveys", "assessments"
  add_foreign_key "assessment_surveys", "surveys"
  add_foreign_key "assessment_transitions", "assessments"
  add_foreign_key "departments", "assessments"
  add_foreign_key "employees", "organisations"
  add_foreign_key "locations", "assessments"
  add_foreign_key "locations", "users", column: "representative_id"
  add_foreign_key "organisations", "users", column: "owner_id"
  add_foreign_key "questions", "questions", column: "old_question_id"
  add_foreign_key "questions", "sections"
  add_foreign_key "recommendations", "questions"
  add_foreign_key "sections", "surveys"
  add_foreign_key "self_assessments", "users"
  add_foreign_key "staff_surveys", "employees"
  add_foreign_key "student_surveys", "students"
  add_foreign_key "students", "organisations"
  add_foreign_key "submissions", "departments"
  add_foreign_key "submissions", "locations"
  add_foreign_key "users", "organisations", column: "viewable_organisation_id"
end
