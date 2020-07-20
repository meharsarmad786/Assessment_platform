class MoveInformationFieldsToAssessment < ActiveRecord::Migration[6.0]
  def up
    # Only the organisation owner completes these fields, so it doesn't make
    # sense for them to be on every self-assessment, as we have reps that can
    # complete those too. The answers to these fields could change for an
    # organisation between Assessments, so we don't want to store them on the
    # organisation.
    add_column :assessments, :gender_pay_gap, :integer
    add_column :assessments, :female_led, :boolean
    add_column :assessments, :equal_leadership, :boolean
    add_column :assessments, :equal_management, :boolean

    SelfAssessment.find_each do |self_assessment|
      self_assessment.submission.assessment.update(
        gender_pay_gap: self_assessment.gender_pay_gap,
        female_led: self_assessment.female_led,
        equal_leadership: self_assessment.equal_leadership,
        equal_management: self_assessment.equal_management
      )
    end

    remove_column :self_assessments, :gender_pay_gap
    remove_column :self_assessments, :female_led
    remove_column :self_assessments, :equal_leadership
    remove_column :self_assessments, :equal_management
  end

  def down
    add_column :self_assessments, :gender_pay_gap, :integer
    add_column :self_assessments, :female_led, :boolean
    add_column :self_assessments, :equal_leadership, :boolean
    add_column :self_assessments, :equal_management, :boolean

    Assessment.find_each do |assessment|
      assessment.self_assessments.update_all(
        gender_pay_gap: assessment.gender_pay_gap,
        female_led: assessment.female_led,
        equal_leadership: assessment.equal_leadership,
        equal_management: assessment.equal_management
      )
    end

    remove_column :assessments, :gender_pay_gap
    remove_column :assessments, :female_led
    remove_column :assessments, :equal_leadership
    remove_column :assessments, :equal_management

    change_column_null :self_assessments, :gender_pay_gap, false
    change_column_null :self_assessments, :female_led, false
    change_column_null :self_assessments, :equal_leadership, false
    change_column_null :self_assessments, :equal_management, false
  end
end
