require "rails_helper"
Rails.application.load_tasks

RSpec.describe "import_questions.rake" do
  it "creates new sections and new questions" do
    skip "this rake task is broken"
    ENV["FILE_PATH"] = 'spec/fixtures/sample_survey_questions.csv'

    expect{ Rake::Task["setup:import_questions"].invoke }
      .to change{ Section.count }.from(0).to(5)
      .and change { Question.count }.from(0).to(54)
      .and change {Question.where(reverse_score: true).count}.from(0).to(12)
  end
end
