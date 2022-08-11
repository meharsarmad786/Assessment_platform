class AddPositionToCountries < ActiveRecord::Migration[6.1]
  def change
    add_column :countries, :position, :integer
  end
end
