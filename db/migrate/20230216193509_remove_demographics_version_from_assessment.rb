class RemoveDemographicsVersionFromAssessment < ActiveRecord::Migration[6.1]
  def change
    remove_column :assessments, :demographics_version
  end
end
