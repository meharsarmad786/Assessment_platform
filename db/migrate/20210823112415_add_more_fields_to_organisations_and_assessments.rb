class AddMoreFieldsToOrganisationsAndAssessments < ActiveRecord::Migration[6.1]
  def change
    add_column :organisations, :owner_is_senior, :bool
    add_column :organisations, :represented_organisation, :string
    add_column :assessments, :age_phase, :string
    add_column :assessments, :students_on_role, :integer
    add_column :assessments, :full_time_staff, :integer
    add_column :assessments, :part_time_staff, :integer
    add_column :assessments, :focusing_on_whole_setting, :string
    add_column :assessments, :cluster_is_using_gec, :bool
    add_column :assessments, :existing_equalities_policy, :bool
  end
end
