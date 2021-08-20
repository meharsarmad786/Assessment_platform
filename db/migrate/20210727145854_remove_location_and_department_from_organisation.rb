class RemoveLocationAndDepartmentFromOrganisation < ActiveRecord::Migration[6.1]
  def change
    remove_column :departments, :organisation_id
    remove_column :locations, :organisation_id
  end
end
