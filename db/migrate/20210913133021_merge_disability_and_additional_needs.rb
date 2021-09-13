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

    # Get users with data in their assessment where someone answered 'prefer
    # not to say' for additional needs and remove them.
    users = exec_query <<~SQL.squish
      SELECT u.email
      FROM
        aggregated_answers
        JOIN assessments a ON aggregated_answers.assessment_id = a.id
        JOIN organisations o ON a.organisation_id = o.id
        JOIN users u ON o.owner_id = u.id
      WHERE
        additional_needs = 2
      GROUP BY
        u.email
    SQL
    users.each do |user|
      puts "Deleting #{user["email"]}"
      User.find_by(email: user["email"]).destroy
    end
    # Same for in-progress assessments
    users = exec_query <<~SQL.squish
      SELECT u.email
      FROM
        employee_assessments
        JOIN employees e ON employee_assessments.employee_id = e.id
        JOIN organisations o ON e.organisation_id = o.id
        JOIN users u ON o.owner_id = u.id
      WHERE
        additional_needs = 2
      GROUP BY
        u.email
    SQL
    users.each do |user|
      puts "Deleting #{user["email"]}"
      User.find_by(email: user["email"]).destroy
    end

    remove_column :employee_assessments, :additional_needs
    remove_column :aggregated_answers, :additional_needs
  end

  def down
    warn <<~WARN.squish
      This migration also deleted any accounts with invalid data (where
      employees had answered prefer not to say to additional needs)"
    WARN

    add_column :employee_assessments, :additional_needs, :integer
    add_column :aggregated_answers, :additional_needs, :integer

    # Migrate the data. Use raw SQL to avoid any model code changes
    execute <<~SQL.squish
      /* Update <both> to <yes, yes> */
      UPDATE
        aggregated_answers
      SET disability = 0, additional_needs = 0
      WHERE disability = 4;

      /* Update <additional_needs> to <no, yes> */
      UPDATE
        aggregated_answers
      SET disability = 1, additional_needs = 0
      WHERE disability = 3;

      /* Do the same for in-progress assessments */
      UPDATE
        employee_assessments
      SET disability = 0, additional_needs = 0
      WHERE disability = 4;

      UPDATE
        employee_assessments
      SET disability = 1, additional_needs = 0
      WHERE disability = 3;
    SQL
  end
end
