class AddSchoolTypeToOrganisation < ActiveRecord::Migration[6.1]
  def change
    add_column :organisations, :school_type, :string
    add_column :assessments, :num_of_schools, :integer
  end
end
