require 'rails_helper'

RSpec.describe 'Using the save button', type: :feature do
  context 'as a rep/admin' do
    let!(:assessment) { FactoryBot.create :assessment, :self_assessment_launched }
    let(:survey) { assessment.representative_survey }
    let!(:section) { FactoryBot.create(:section, :school_representative, :with_questions, number: 1, survey: survey) }
    let(:user) { FactoryBot.create :user, :confirmed }

    it 'saves your progress, brings you back to the section' do
      # Get some stuff set up to save time
      assessment.organisation.update({
        name: FFaker::Company.name,
        urn: '1234',
        educational_setting_type: 'Primary',
        website: 'www.example.com',
        cluster_chain_or_mat: 'no',
        student_body_makeup: 'mixed_sex',
        represented_organisation: FFaker::Company.name,
        owner_is_senior: true,
        reason_for_signup: FFaker::Company.catch_phrase,
        owner: user
      })
      sign_in_and_otp user
      visit '/'
      click_link 'Complete Self Assessment'
      complete_self_assessment_section(section)
      click_button 'Save progress'

      # Still the same section
      expect(page).to have_text(section.lead)
      # With a notice about progress being saved
      expect(page).to have_text('Progress saved')
      # And your submissions still visible
      expect(find_field("answers_#{section.questions.first.id}_yes")).to be_checked
    end
  end

  context 'as an employee' do
    let(:email) { FFaker::Internet.email }
    let(:assessment) { create(:assessment, :employee_assessment_launched) }
    let(:survey) { assessment.employee_survey }
    let(:organisation) { assessment.organisation }
    let!(:section) { create(:section, :school_employee, :with_questions, number: 1, survey: survey) }

    it 'saves your progress, brings you back to the section' do
      token = MagicLink.for(email, organisation)
      visit employees_sign_in_path(token: token)
      click_link "Let's do this!"
      page.choose("answers_#{section.questions.first.id}_value_agree")
      click_button 'Save progress'

      # Still the same section
      expect(page).to have_text(section.lead)
      # With a notice about progress being saved
      expect(page).to have_text('Progress saved')
      # And your submissions still visible
      expect(find_field("answers_#{section.questions.first.id}_value_agree")).to be_checked
    end
  end
end
