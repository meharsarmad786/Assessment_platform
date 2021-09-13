# 2021-09-13 We swapped from disability & additional needs being two
# demographics to just being one demographic because we were concerned about
# the complexity of grouping results across two questions.
class MergeDisabilityAndAdditionalNeeds < ActiveRecord::Migration[6.1]
  def up
    # Migrate the data. Use raw SQL to avoid any model code changes
    execute <<~SQL.squish
      /* Update <yes, yes> to <both> */
      UPDATE
        aggregated_answers
      SET disability = 4
      WHERE disability = 0
      AND additional_needs = 0;

      /* Update <no, yes> to <additional_needs> */
      UPDATE
        aggregated_answers
      SET disability = 3
      WHERE disability = 1
      AND additional_needs = 0;

      /* Do the same for in-progress assessments */
      UPDATE
        employee_assessments
      SET disability = 4
      WHERE disability = 0
      AND additional_needs = 0;

      UPDATE
        employee_assessments
      SET disability = 3
      WHERE disability = 1
      AND additional_needs = 0;
    SQL
    remove_column :employee_assessments, :additional_needs
    remove_column :aggregated_answers, :additional_needs
  end

  def down
    # Migrate the data. Use raw SQL to avoid any model code changes
    execute <<~SQL.squish
      /* Update <both> to <yes, yes> */
      UPDATE
        aggregated_answers
      SET disability = 0, aditional_needs = 0
      WHERE disability = 4;

      /* Update <additional_needs> to <no, yes> */
      UPDATE
        aggregated_answers
      SET disability = 1, additional_needs = 0
      WHERE disability = 3;

      /* Do the same for in-progress assessments */
      UPDATE
        employee_assessments
      SET disability = 0, aditional_needs = 0
      WHERE disability = 4;

      UPDATE
        employee_assessments
      SET disability = 1, additional_needs = 0
      WHERE disability = 3;
    SQL
    add_column :employee_assessments, :additional_needs, :integer
    add_column :aggregated_answers, :additional_needs, :integer
  end
end
