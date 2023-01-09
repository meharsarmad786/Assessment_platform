class RemoveOrganisationTypeFromActiveSurveys < ActiveRecord::Migration[6.1]
  def up
    remove_column :active_surveys, :organisation_type, :integer
  end

  def down
    add_column :active_surveys, :organisation_type, :integer
  end
end
