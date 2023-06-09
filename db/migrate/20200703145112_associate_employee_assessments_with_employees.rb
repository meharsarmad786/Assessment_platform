class AssociateEmployeeAssessmentsWithEmployees < ActiveRecord::Migration[6.0]
  def up
    #  Can't reaaaaally do this if we have any employee assessments already;
    # make the user get rid of them.
    if ActiveRecord::Base.connection.table_exists? 'employee_assessments'
      record_count = ActiveRecord::Base.connection.execute('SELECT COUNT(*) FROM employee_assessments').first[0].to_i
      if record_count > 0
        raise "Cannot associate employee assessments with employees with existing
        assessments in the database; delete them first and then re-run migrations".squish
      end
    end

    if ActiveRecord::Base.connection.column_exists? :employee_assessments, :user_id
      remove_column :employee_assessments, :user_id
    end
    add_column :employee_assessments, :employee_id, :integer
    add_foreign_key :employee_assessments, :employees
    add_index :employee_assessments, :employee_id
  end

  def down
    if ActiveRecord::Base.connection.table_exists? 'employee_assessments'
      record_count = ActiveRecord::Base.connection.execute('SELECT COUNT(*) FROM employee_assessments').first[0].to_i
      if record_count > 0
        raise "Cannot associate employee assessments with users with existing
        assessments in the database; delete them first and then re-run migrations".squish
      end
    end

    if ActiveRecord::Base.connection.column_exists? :employee_assessments, :employee_id
      remove_column :employee_assessments, :employee_id
    end
    add_column :employee_assessments, :user_id, :integer
    add_foreign_key :employee_assessments, :users
    add_index :employee_assessments, :user_id
  end
end
