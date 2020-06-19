require "rails_helper"
Rails.application.load_tasks

RSpec.describe "import_questions.rake" do
  it "creates new sections and new questions" do

    ENV["FILE_PATH"] = 'spec/fixtures/sample_survey_questions.csv'

    expect{ Rake::Task["one_off:import_questions"].invoke }
      .to change{ Section.count }.from(0).to(2)
      .and change { Question.count }.from(0).to(3)
  end
end
