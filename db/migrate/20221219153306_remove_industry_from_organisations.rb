class RemoveIndustryFromOrganisations < ActiveRecord::Migration[6.1]
  def up
    remove_column :organisations, :industry, :integer
  end

  def down
    add_column :organisations, :industry, :integer
  end
end
