class AddScopeToSectionIndex < ActiveRecord::Migration[6.0]
  def up
    remove_index :sections, :number
    add_index :sections, [:number, :survey], unique: true
  end

  def down
    remove_index :sections, [:number, :survey]
    add_index :sections, :number, unique: true
  end
end
