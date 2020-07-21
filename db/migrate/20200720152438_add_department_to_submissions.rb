class AddDepartmentToSubmissions < ActiveRecord::Migration[6.0]
  def change
    add_reference :submissions, :department, null: true, foreign_key: true
  end
end
