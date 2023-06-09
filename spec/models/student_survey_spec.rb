require 'rails_helper'

RSpec.describe StudentSurvey, type: :model do
  let!(:student_survey) { create :student_survey }

  it 'is valid' do
    expect(student_survey).to be_valid
  end

  it 'belongs to a student' do
    expect(student_survey.student).to be_present
  end
end
