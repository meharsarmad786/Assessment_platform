class CreateOrganisationTypes < ActiveRecord::Migration[6.1]
  def change
    create_table :organisation_types do |t|
      t.string :name
      t.string :friendly_id

      t.timestamps
    end
  end
end
