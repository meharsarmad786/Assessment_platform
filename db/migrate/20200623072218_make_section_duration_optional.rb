class MakeSectionDurationOptional < ActiveRecord::Migration[6.0]
  def change
    change_column_null :sections, :duration, true
  end
end
