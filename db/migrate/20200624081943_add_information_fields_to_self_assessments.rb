class AddInformationFieldsToSelfAssessments < ActiveRecord::Migration[6.0]
  def change
    # Unlike organisation fields (e.g. name), these can change each 
    # self-assessment. If we decide some organisation fields change too, we can
    # shift them over; I've just picked what I think is a sensible split for
    # now.
    add_column :self_assessments, :gender_pay_gap, :integer
    add_column :self_assessments, :female_led, :boolean
    add_column :self_assessments, :equal_leadership, :boolean
    add_column :self_assessments, :equal_management, :boolean

    reversible do |dir|
      dir.up do
        SelfAssessment.update_all(
          gender_pay_gap: 0,
          female_led: false,
          equal_leadership: false,
          equal_management: false
        )
      end
    end

    change_column_null :self_assessments, :gender_pay_gap, false
    change_column_null :self_assessments, :female_led, false
    change_column_null :self_assessments, :equal_leadership, false
    change_column_null :self_assessments, :equal_management, false
  end
end
