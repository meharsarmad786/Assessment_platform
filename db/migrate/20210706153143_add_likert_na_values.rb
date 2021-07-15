class AddLikertNaValues < ActiveRecord::Migration[6.1]
  def change
    create_table :likert_na_values do |t|
      t.integer :chosen_option

      t.timestamps
    end
  end
end
