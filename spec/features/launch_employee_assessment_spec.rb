require 'rails_helper'

RSpec.describe 'Launching the employee assessment', js: true, type: :feature do
  context 'as an organisation owner' do
    let!(:section) { FactoryBot.create :section, :school_representative, :with_questions }
    let(:assessment) { FactoryBot.create :assessment, :self_assessment_launched }
    let(:submission) { FactoryBot.create :submission, :representative, assessment: assessment }
    let(:user) { submission.result.user }

    before do
      # Make sure the submission belongs to both the user, and their assessment.
      submission.update(assessment: assessment)
      submission.result.update(user: user)
      assessment.organisation.update(owner: user)
      sign_in_and_otp user
    end

    context 'before completing my organisation profile' do
      it 'I cannot launch an assessment' do
        visit root_path
        expect(page).to have_button('Launch Assessment', disabled: true)
      end
    end

    context 'after completing my organisation profile' do
      before do
        assessment.update!(
          country: create(:country)
        )
        assessment.organisation.update!(
          urn: '1234',
          educational_setting_type: 'Primary',
          website: 'www.example.com',
          cluster_chain_or_mat: 'no',
          student_body_makeup: 'mixed_sex',
          represented_organisation: FFaker::Company.name,
          owner_is_senior: true,
          reason_for_signup: 'I love the GEC'
        )
      end

      context 'before completing my self assessment' do
        it 'I cannot launch an assessment' do
          visit root_path
          expect(page).to have_button('Launch Assessment', disabled: true)
        end
      end

      context 'after completing my self assessment' do
        before do
          submission.update(submitted_at: Time.now)
          assessment.transition_to! :self_assessment_closed
        end

        it 'I can launch an assessment' do
          visit root_path
          click_link 'Launch Assessment'
          expect(page).to have_content 'You have launched your employee assessments'
        end
      end
    end
  end
end
