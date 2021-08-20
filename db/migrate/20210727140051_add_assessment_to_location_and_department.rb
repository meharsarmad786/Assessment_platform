class AddAssessmentToLocationAndDepartment < ActiveRecord::Migration[6.1]
  def change
    add_reference :locations, :assessment, index: true, foreign_key: true
    add_reference :departments, :assessment, index: true, foreign_key: true
  end
end



