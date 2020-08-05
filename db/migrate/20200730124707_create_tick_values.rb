class CreateTickValues < ActiveRecord::Migration[6.0]
  def change
    create_table :tick_values do |t|
      t.jsonb :options

      t.timestamps
    end
  end
end
