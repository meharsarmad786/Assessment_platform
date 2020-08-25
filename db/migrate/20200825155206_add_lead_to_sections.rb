class AddLeadToSections < ActiveRecord::Migration[6.0]
  def change
    add_column :sections, :lead, :string, null: false
  end
end
