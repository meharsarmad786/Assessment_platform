class AddSurveyIdToSection < ActiveRecord::Migration[6.1]
  def change
    add_reference :sections, :survey, index: true
  end
end
