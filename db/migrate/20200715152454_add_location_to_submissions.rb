class AddLocationToSubmissions < ActiveRecord::Migration[6.0]
  def change
    add_reference :submissions, :location, foreign_key: { to_table: :locations }
  end
end
