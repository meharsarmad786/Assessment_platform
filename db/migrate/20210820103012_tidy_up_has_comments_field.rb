# Our existing surveys have questions that actually shouldn't have
# comments by default; only likerts have comments
class TidyUpHasCommentsField < ActiveRecord::Migration[6.1]
  def up
    change_column_default :questions, :has_comments, false
    Question.where(response_type: ["tick", "progress"]).joins(section: :survey)
      .where(surveys: { name: ["2020 Business SA", "2020 Business EA", "2020 Education SA", "2020 Education EA"] })
      .update_all(has_comments: false)
  end

  def down
    change_column_default :questions, :has_comments, true
    Question.where(response_type: ["tick", "progress"]).joins(section: :survey)
      .where(surveys: { name: ["2020 Business SA", "2020 Business EA", "2020 Education SA", "2020 Education EA"] })
      .update_all(has_comments: true)
  end
end
