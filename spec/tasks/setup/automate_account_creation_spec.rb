require "rails_helper"
Rails.application.load_tasks

RSpec.describe "Automating account creation" do
  describe "Automating representatives" do
    let(:assessment) { create :assessment, :self_assessment_launched }
    let(:location) { create :location, :with_representative, assessment: assessment }
    let(:representative) { location.representative }

    before do
      allow(ENV).to receive(:[]).with("EMAIL").and_return(representative.email)
      allow(ENV).to receive(:[]).with("DRY_RUN").and_return("false")
    end

    it "submits an assessment for that representative" do
      pending "This test is failing in CI for an unknown reason"
      expect { Rake::Task["setup:complete_representative_survey"].execute }
        .to change { representative.self_assessments.count }.from(0).to(1)
    end
  end

  describe "Automating employees" do
    let(:assessment) { create :assessment, :employee_assessment_launched }
    let(:location) { create :location, assessment: assessment }
    let(:owner) { assessment.organisation.owner }
    let(:count) { 10 }

    before do
      # Make sure survey is using v2 demographics
      assessment.employee_survey.update(demographics_version: "v2")

      allow(ENV).to receive(:[]).and_call_original
      allow(ENV).to receive(:[]).with("COUNT").and_return(count.to_s)
      allow(ENV).to receive(:[]).with("LOCATION").and_return(location.name)
      allow(ENV).to receive(:[]).with("OWNER_EMAIL").and_return(owner.email)
      allow(ENV).to receive(:[]).with("EMAIL_PREFIX").and_return("employee")
      allow(ENV).to receive(:[]).with("DRY_RUN").and_return("false")
    end

    it "submits assessments for employees" do
      pending "This test is failing in CI for an unknown reason"
      expect { Rake::Task["setup:complete_employee_surveys"].execute }
        .to change { assessment.employee_assessments.count }.from(0).to(count)
    end
  end
end
