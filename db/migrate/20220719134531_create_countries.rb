class CreateCountries < ActiveRecord::Migration[6.1]
  def change
    create_table :countries do |t|
      t.string :name, index: { unique: true }, null: false
      t.string :hidden_demographics, array: true, null: false, default: []

      t.timestamps
    end
  end
end
