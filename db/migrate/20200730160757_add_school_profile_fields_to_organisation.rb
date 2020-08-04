class AddSchoolProfileFieldsToOrganisation < ActiveRecord::Migration[6.0]
  def change
    add_column :organisations, :urn, :string
    add_column :organisations, :educational_setting_type, :string
    add_column :organisations, :website, :string
    add_column :organisations, :cluster_chain_or_mat, :string
    add_column :organisations, :student_body_makeup, :integer
  end
end
