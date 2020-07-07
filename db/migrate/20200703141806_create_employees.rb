class CreateEmployees < ActiveRecord::Migration[6.0]
  def change
    create_table :employees do |t|
      t.references :organisation, null: false, foreign_key: true
      t.string :email, null: false

      t.timestamps
    end

    # Only one employee (email) per organisation
    add_index :employees, [:organisation_id, :email], unique: true
  end
end
