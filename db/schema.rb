# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `rails
# db:schema:load`. When creating a new database, `rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema.define(version: 2020_06_29_160335) do

  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "answers", force: :cascade do |t|
    t.bigint "self_assessment_id", null: false
    t.bigint "question_id", null: false
    t.integer "answer_value"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["question_id"], name: "index_answers_on_question_id"
    t.index ["self_assessment_id"], name: "index_answers_on_self_assessment_id"
  end

  create_table "organisations", force: :cascade do |t|
    t.string "name"
    t.string "industry"
    t.text "reason_for_signup"
    t.bigint "owner_id"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["owner_id"], name: "index_organisations_on_owner_id"
  end

  create_table "questions", force: :cascade do |t|
    t.string "title", null: false
    t.integer "number", null: false
    t.bigint "section_id", null: false
    t.integer "response_type", null: false
    t.text "help"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["section_id"], name: "index_questions_on_section_id"
  end

  create_table "sections", force: :cascade do |t|
    t.integer "duration"
    t.integer "number", null: false
    t.integer "survey", null: false
    t.text "title", null: false
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["number", "survey"], name: "index_sections_on_number_and_survey", unique: true
  end

  create_table "self_assessments", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.datetime "submitted_at"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.integer "gender_pay_gap", null: false
    t.boolean "female_led", null: false
    t.boolean "equal_leadership", null: false
    t.boolean "equal_management", null: false
    t.index ["user_id"], name: "index_self_assessments_on_user_id"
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
    t.boolean "assessment_launched"
    t.index ["confirmation_token"], name: "index_users_on_confirmation_token", unique: true
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "answers", "questions"
  add_foreign_key "answers", "self_assessments"
  add_foreign_key "organisations", "users", column: "owner_id"
  add_foreign_key "questions", "sections"
  add_foreign_key "self_assessments", "users"
end
