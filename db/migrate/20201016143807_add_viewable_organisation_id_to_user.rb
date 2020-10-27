class AddViewableOrganisationIdToUser < ActiveRecord::Migration[6.0]
  def change
    add_reference :users, :viewable_organisation, null: true, foreign_key: { to_table: :organisations }
  end
end
