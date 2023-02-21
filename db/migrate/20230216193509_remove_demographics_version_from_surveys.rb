class RemoveDemographicsVersionFromSurveys < ActiveRecord::Migration[6.1]
  def change
    remove_column :surveys, :demographics_version, :integer, null: true
  end
end
