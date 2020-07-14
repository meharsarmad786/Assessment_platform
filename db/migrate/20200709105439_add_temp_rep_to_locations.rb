class AddTempRepToLocations < ActiveRecord::Migration[6.0]
  def change
    add_column :locations, :temp_representative_name, :string
    add_column :locations, :temp_representative_email, :string
  end
end
