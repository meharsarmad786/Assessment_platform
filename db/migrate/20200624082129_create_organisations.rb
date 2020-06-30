class CreateOrganisations < ActiveRecord::Migration[6.0]
  def change
    create_table :organisations do |t|
      # These are added during the first self-assessment
      t.string :name
      t.string :industry
      t.text :reason_for_signup
      # This may be unnecessary, but we'll go for it anyway for now.
      t.references :owner, foreign_key: { to_table: :users }

      t.timestamps
    end
  end
end
