require 'rails_helper'

RSpec.describe 'Answering tickbox questions' do

  context 'as an employee' do
    let(:assessment) { create(:assessment, :employee_assessment_launched) }
    let!(:section) { create(:section, :tick, :business_employee, number: 1, survey: assessment.employee_survey)}
    let!(:submission) { create :submission, :employee }
    let(:email) { FFaker::Internet.email }
    let(:token) { MagicLink.for(email, assessment.organisation) }

    before do
      visit employees_sign_in_path(token: token)
      click_link "Let's do this!"
    end

    it 'saves your answers' do
      option = section.questions.first.options.first
      check option
      click_button 'Save progress'
      expect(page).to have_checked_field(option)
    end

    it 'saves your comments' do
      Question.update_all(has_comments: true)
      fill_in "answers_#{section.questions.first.id}_comment", with: 'Comment!'
      click_button 'Save progress'
      expect(page).to have_text('Comment!')
    end
  end

  context 'as a representative' do
    let(:assessment) { create(:assessment, :self_assessment_launched) }
    let!(:section) { create(:section, :tick, :business_representative,  number: 1, survey: assessment.representative_survey)}

    it 'saves your answers' do
      sign_in_and_otp assessment.organisation.owner
      visit '/'
      click_link 'Complete Self Assessment'
      option = section.questions.first.options.first
      check option
      click_button 'Save progress'
      expect(page).to have_checked_field(option)
    end
  end
end
