require 'rails_helper'

RSpec.describe 'Completing the Employee Assessment' do
  let!(:section) { FactoryBot.create :section, survey: :employee }
  let!(:submission) { FactoryBot.create :submission, :employee }

  context 'with a new employee' do
    let(:email) { FFaker::Internet.email }
    let(:assessment) { create(:assessment) }
    let(:organisation) { assessment.organisation }
    let!(:section) { FactoryBot.create(:section, :employee, :with_questions, number: 1)}
    let!(:section_2) { FactoryBot.create(:section, :employee, :with_questions, number: 2)}
 
    before do
      # Make a token. One day I'd like this test to cover the magic link
      # journey but I'm just trying to fix the existing tests for now. We'll
      # need to be able to read emails from tests and stuff and that's gonna
      # take time, and it's 4:30pm on a Friday.
      #
      # At least I've simulated the arrival.
      token = MagicLink.for(email, organisation)
      visit employees_sign_in_path(token: token)
      click_link "Let's do this!"
    end
    
    context "if the user doesn't complete the form" do
      scenario 'the user is prompted to complete the form' do
        click_button 'Continue'
        expect(page).to have_content 'Please complete all the questions'
      end
    end

    context "if the user partially completes the form" do
      scenario 'the user is prompted to complete the form' do
        expect(page).to have_content section.questions.first.title
        page.choose("answers_#{section.questions.first.id}_agree")
        click_button 'Continue'
        expect(page).to have_content section.questions.first.title
        expect(page).to have_content 'Please complete all the questions'
      end
    end

    context 'if the user completes the form' do
      before do
        page.choose("answers_#{section.questions.first.id}_agree")
        page.choose("answers_#{section.questions.second.id}_agree")
        page.choose("answers_#{section.questions.third.id}_agree")
        page.choose("answers_#{section.questions.fourth.id}_agree")
        page.choose("answers_#{section.questions.fifth.id}_agree")
        click_button 'Continue'
      end

      scenario 'they are taken to the next section' do
        expect(page).to have_content(section_2.title)
        expect(page).to have_content(section_2.questions.first.title)
      end

      context 'if the user completes the whole assessment' do
        before do
          page.choose("answers_#{section_2.questions.first.id}_agree")
          page.choose("answers_#{section_2.questions.second.id}_agree")
          page.choose("answers_#{section_2.questions.third.id}_agree")
          page.choose("answers_#{section_2.questions.fourth.id}_agree")
          page.choose("answers_#{section_2.questions.fifth.id}_agree")
          click_button 'Continue'
        end

        scenario 'they are asked for some personal details' do
          expect(page).to have_content 'Before you finish...'
          expect(page).to have_content 'Your organisation wants to see how different groups are affected'
        end

        scenario 'they must fill in all the personal details to finish' do
          choose 'employee_assessment_gender_man'
          click_button 'Confirm and submit assessment'
          expect(page).to_not have_content 'Thank you for completing your assessment'
          expect(page).to have_content 'Please complete all the questions'
        end

        scenario 'they can complete their personal details' do
          choose 'employee_assessment_sex_male'
          choose 'employee_assessment_gender_man'
          choose 'employee_assessment_sexuality_lgbtq'
          choose 'employee_assessment_religion_hindu'
          choose 'employee_assessment_parental_status_carer'
          choose 'employee_assessment_disability_no'
          choose 'employee_assessment_belief_in_equal_opportunities_yes'
          click_button 'Confirm and submit assessment'
          expect(page).to have_content 'Thank you for completing your assessment'
        end
      end
    end

  end
end
