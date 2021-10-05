# 2021-10-05 we are merging non_binary and gender_variant to be non_binary for gender as well as
# Merging not_listed and lqbq to be lgbq for sexuality

class MergeGenderValuesAndSexualityValuesDemographics < ActiveRecord::Migration[6.1]
  def up
    execute <<~SQL.squish
      /* Update not_listed to be lgbq for sexuality options */
      UPDATE
        aggregated_answers
      SET sexuality = 0
      WHERE sexuality = 3;

      /* Update variant_identity to non_binary for gender options */
      UPDATE
        aggregated_answers
      SET gender = 4
      WHERE gender = 7;

      /* Do the same for in-progress assessments */
      UPDATE
        employee_assessments
      SET sexuality = 0
      WHERE sexuality = 3;

      UPDATE
        employee_assessments
      SET gender = 4
      WHERE gender = 7;
    SQL
  end

  def down
    raise ActiveRecord::IrreversibleMigration
  end
end
