class AddMembershipActiveToOrganisation < ActiveRecord::Migration[6.1]
  def change
    add_column :organisations, :membership_active, :boolean, default: true, null: false
    add_column :organisations, :membership_active_from, :datetime
  end
end
