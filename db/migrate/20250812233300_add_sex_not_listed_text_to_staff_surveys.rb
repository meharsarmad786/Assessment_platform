class AddSexNotListedTextToStaffSurveys < ActiveRecord::Migration[6.1]
  def change
    add_column :staff_surveys, :sex_not_listed_text, :string
  end
end


