class AddMarkToAssessments < ActiveRecord::Migration[6.0]
  def change
    add_column :assessments, :mark, :integer
  end
end
