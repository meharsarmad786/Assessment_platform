class RemoveOrganisationTypeFromSurveys < ActiveRecord::Migration[6.1]
  def up
    remove_column :surveys, :organisation_type, :integer
  end

  def down
    add_column :surveys, :organisation_type, :integer
  end
end
