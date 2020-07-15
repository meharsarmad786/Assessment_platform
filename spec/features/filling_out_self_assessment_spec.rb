require 'rails_helper'

RSpec.describe 'Filling out a self-assessment', type: :feature do
  let!(:section) { FactoryBot.create(:section, :representative, :with_questions, number: 1)}
  let!(:section_2) { FactoryBot.create(:section, :representative, :with_questions, number: 2)}
  let!(:assessment) { FactoryBot.create :assessment, :self_assessment_launched }
  let(:user) { FactoryBot.create :user, :confirmed }

  context 'without signing in' do
    scenario 'cannot launch a self assessment' do
      visit '/self_assessments/new'
      expect(page).to have_content 'You need to sign in or sign up before continuing.'
      expect(page).not_to have_content 'Launch self assessment'
    end
  end

  context 'as an organisation owner' do
    let(:organisation_name) { FFaker::Company.name }
    let(:industry) { Industry.names.sample }
    let(:gender_pay_gap) { 0 }
    let(:reason_for_signup) { FFaker::Company.catch_phrase }

    before do
      assessment.organisation.update(owner: user)
      sign_in user
      visit '/'
    end

    context 'without locations' do
      before do
        click_link 'Complete self-assessment'
      end

      context 'after submitting my organisation information' do
        before do
          fill_in 'organisation[name]', with: organisation_name
          select industry, from: 'organisation_industry'
          fill_in 'self_assessment[gender_pay_gap]', with: gender_pay_gap
          fill_in 'organisation[reason_for_signup]', with: reason_for_signup
          choose 'self_assessment_female_led_yes'
          choose 'self_assessment_equal_leadership_yes'
          choose 'self_assessment_equal_management_yes'

          click_button 'Next'
        end

        it 'shows me a section' do
          expect(page).to have_content section.title
          expect(page).to have_content('Yes')
          expect(page).to have_content('In progress')
          expect(page).to have_content('No') 
          expect(page).to have_content("I don't know")
        end


        context "if the user doesn't complete the form" do
          scenario 'the user is prompted to complete the form' do
            click_button 'Next'
            expect(page).to have_content 'Please complete all the questions'
            expect(page).to have_content section.title
          end
        end

        context "if the user partially completes the form" do
          scenario 'the user is prompted to complete the form' do
            page.choose("answers_#{section.questions.first.id}_yes")
            click_button 'Next'
            expect(page).to have_content 'Please complete all the questions'
            expect(page).to have_content section.title
          end
        end

        context 'if the user completes the form' do
          scenario 'they are taken to the next section' do
            page.choose("answers_#{section.questions.first.id}_yes")
            page.choose("answers_#{section.questions.second.id}_yes")
            page.choose("answers_#{section.questions.third.id}_yes")
            page.choose("answers_#{section.questions.fourth.id}_yes")
            page.choose("answers_#{section.questions.fifth.id}_yes")
            click_button 'Next'
            expect(page).to have_content(section_2.title)
            expect(page).to have_content(section_2.questions.first.title)
          end
        end

        context 'if the user completes the self-assessement' do
          scenario 'they are taken to the dashboard and shown a thank you message' do
            page.choose("answers_#{section.questions.first.id}_yes")
            page.choose("answers_#{section.questions.second.id}_yes")
            page.choose("answers_#{section.questions.third.id}_yes")
            page.choose("answers_#{section.questions.fourth.id}_yes")
            page.choose("answers_#{section.questions.fifth.id}_yes")
            click_button 'Next'
            page.choose("answers_#{section_2.questions.first.id}_yes")
            page.choose("answers_#{section_2.questions.second.id}_yes")
            page.choose("answers_#{section_2.questions.third.id}_yes")
            page.choose("answers_#{section_2.questions.fourth.id}_yes")
            page.choose("answers_#{section_2.questions.fifth.id}_yes")
            click_button 'Submit Assessment'
            expect(page).to have_content 'Thank you for completing your self-assessment'
            expect(page).to have_current_path root_path
          end
        end

      end
    end

    context 'with locations' do
      let!(:locations) { FactoryBot.create_list :location, 5, organisation: organisation }

    end
  end

  context 'as a rep' do
    let!(:locations) { FactoryBot.create_list :location, 5, :with_representative, organisation: assessment.organisation }
    let(:rep) { locations.first.representative }

    before do
      rep.update(confirmed_at: Time.now)
      sign_in rep
      visit '/'
    end

    it 'can fill out the self-assessment' do
      expect(page).to have_content "#{rep.representative_for.first.name} Self-Assessment"
      click_link "Complete self-assessment"
      page.choose("answers_#{section.questions.first.id}_yes")
      page.choose("answers_#{section.questions.second.id}_yes")
      page.choose("answers_#{section.questions.third.id}_yes")
      page.choose("answers_#{section.questions.fourth.id}_yes")
      page.choose("answers_#{section.questions.fifth.id}_yes")
      click_button 'Next'
      page.choose("answers_#{section_2.questions.first.id}_yes")
      page.choose("answers_#{section_2.questions.second.id}_yes")
      page.choose("answers_#{section_2.questions.third.id}_yes")
      page.choose("answers_#{section_2.questions.fourth.id}_yes")
      page.choose("answers_#{section_2.questions.fifth.id}_yes")
      click_button 'Submit Assessment'
      expect(page).to have_content 'Thank you for completing your self-assessment'
      expect(page).to have_current_path root_path
    end
  end
end
