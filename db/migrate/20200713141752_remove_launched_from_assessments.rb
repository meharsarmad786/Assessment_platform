class RemoveLaunchedFromAssessments < ActiveRecord::Migration[6.0]
  def up
    # Look for assessments for which the Employee Assessment has been launched.
    Assessment.where(launched: true).each do |assessment|
      unless assessment.in_state? :employee_assessment_launched
        assessment.transition_to! :self_assessment_launched
        assessment.transition_to! :employee_assessment_launched
      end
    end

    remove_column :assessments, :launched
  end

  def down
    add_column :assessments, :launched, :boolean, default: false
    Assessment.in_state(:employee_assessment_launched).each do |assessment|
      assessment.update(launched: true)
    end
  end
end
