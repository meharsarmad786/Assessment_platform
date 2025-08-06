class AddNewDemographicsToSurveys < ActiveRecord::Migration[6.1]
  def change
    # Staff Survey Demographics
    add_column :staff_surveys, :mental_health_experience, :integer
    add_column :staff_surveys, :mental_health_conditions, :json
    add_column :staff_surveys, :neurodiversity_experience, :integer
    add_column :staff_surveys, :neurodiversity_conditions, :json
    add_column :staff_surveys, :disability_experience, :integer
    add_column :staff_surveys, :disability_conditions, :json
    add_column :staff_surveys, :lived_care_experience, :integer
    add_column :staff_surveys, :lived_care_types, :json
    add_column :staff_surveys, :menopause_status, :integer
    add_column :staff_surveys, :menopause_support_needed, :integer
    add_column :staff_surveys, :pregnancy_status, :integer
    add_column :staff_surveys, :caring_responsibilities, :json
    add_column :staff_surveys, :nationality, :string
    add_column :staff_surveys, :languages_spoken, :json
    add_column :staff_surveys, :migration_background, :integer
    add_column :staff_surveys, :migration_type, :integer

    # Student Survey Demographics (simplified)
    add_column :student_surveys, :mental_health_experience, :integer
    add_column :student_surveys, :neurodiversity_experience, :integer
    add_column :student_surveys, :neurodiversity_conditions, :json
    add_column :student_surveys, :lived_care_experience, :integer
    add_column :student_surveys, :nationality, :string
    add_column :student_surveys, :languages_spoken, :json
    add_column :student_surveys, :migration_background, :integer
    add_column :student_surveys, :young_carer_status, :integer

    # Aggregated Answers (for completed surveys)
    add_column :aggregated_answers, :mental_health_experience, :integer
    add_column :aggregated_answers, :mental_health_conditions, :json
    add_column :aggregated_answers, :neurodiversity_experience, :integer
    add_column :aggregated_answers, :neurodiversity_conditions, :json
    add_column :aggregated_answers, :disability_experience, :integer
    add_column :aggregated_answers, :disability_conditions, :json
    add_column :aggregated_answers, :lived_care_experience, :integer
    add_column :aggregated_answers, :lived_care_types, :json
    add_column :aggregated_answers, :menopause_status, :integer
    add_column :aggregated_answers, :menopause_support_needed, :integer
    add_column :aggregated_answers, :pregnancy_status, :integer
    add_column :aggregated_answers, :caring_responsibilities, :json
    add_column :aggregated_answers, :nationality, :string
    add_column :aggregated_answers, :languages_spoken, :json
    add_column :aggregated_answers, :migration_background, :integer
    add_column :aggregated_answers, :migration_type, :integer
    add_column :aggregated_answers, :young_carer_status, :integer
  end
end
