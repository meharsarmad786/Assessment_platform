require "rails_helper"
Rails.application.load_tasks

RSpec.describe "import_questions.rake" do
  it "creates new sections and new questions" do
    # Swap the csv with the fixture csv
    fixtureCsv = Rails.root.join('spec/fixtures/sample_survey_questions.csv')
    allow(Rails).to receive_message_chain(:root, :join)
      .with('survey_questions.csv')
      .and_return(fixtureCsv)

    expect{ Rake::Task["one_off:import_questions"].invoke }
      .to change{ Section.count }.from(0).to(2)
      .and change { Question.count }.from(0).to(3)
  end
end
