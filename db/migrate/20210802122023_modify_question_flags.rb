class ModifyQuestionFlags < ActiveRecord::Migration[6.1]
  def change
    # Rename do_now to important as it's the closest we have.
    rename_column :questions, :do_now, :important
    # And remove do_next as we're just going to have one flag for now.
    remove_column :questions, :do_next, :boolean, default: :false
  end
end
