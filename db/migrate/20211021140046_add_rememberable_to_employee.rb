class AddRememberableToEmployee < ActiveRecord::Migration[6.1]
  def change
    add_column :employees, :remember_created_at, :datetime
    add_column :employees, :remember_token, :string, limit: 20
  end
end
