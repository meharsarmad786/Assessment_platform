class AddHasDepartmentsToOrganisations < ActiveRecord::Migration[6.0]
  def change
    add_column :organisations, :has_departments, :bool
  end
end
