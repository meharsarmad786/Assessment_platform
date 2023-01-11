class RemoveUrnFromOrganisation < ActiveRecord::Migration[6.1]
  def change
    remove_column :organisations, :urn, :string
  end
end
