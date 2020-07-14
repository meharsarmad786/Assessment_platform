class AddNumOfRespondentsToAssessments < ActiveRecord::Migration[6.0]
  def change
    add_column :assessments, :num_of_respondents, :integer
  end
end
