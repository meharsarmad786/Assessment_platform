class AddRecommendedResourcesToQuestions < ActiveRecord::Migration[6.0]
  def change
    add_column :questions, :resource_one, :string
    add_column :questions, :resource_two, :string
    add_column :questions, :resource_three, :string
  end
end
