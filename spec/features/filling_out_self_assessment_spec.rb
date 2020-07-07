require 'rails_helper'

RSpec.describe 'Filling out a self-assessment', type: :feature do

  context 'without signing in' do
    scenario 'cannot launch a self assessment' do
      visit '/self_assessments/new'
      expect(page).to have_content 'You need to sign in or sign up before continuing.'
      expect(page).not_to have_content 'Launch self assessment'
    end
  end

  context 'as an organisation owner' do
    let(:user) { FactoryBot.create :user, :confirmed }
    let!(:section) { FactoryBot.create(:section, :representative, :with_questions, number: 1)}
    let!(:section_2) { FactoryBot.create(:section, :representative, :with_questions, number: 2)}

    let(:organisation_name) { FFaker::Company.name }
    let(:industry) { Industry.names.sample }
    let(:gender_pay_gap) { 0 }
    let(:reason_for_signup) { FFaker::Company.catch_phrase }

    context 'while registering an organisation' do
      context 'and entering information about locations' do
        before do
          sign_in user
          # First we need to launch the assessment
          visit '/assessments/new'
          choose 'locations_yes'
          choose 'departments_no'
          click_button 'Continue'
        end

        it 'I can provide multiple locations', js: true do
          expect(page).to have_content "First let's add the different branches or locations that you'd like to be able to view separately in your results."
          fill_in placeholder: "London", with: 'The Big Smoke'
          click_link 'Add'
          fill_in placeholder: "London", currently_with: "", with: 'The Big Apple'
          click_button 'Continue'
          expect(page).to have_content "Let's just check everything is correct before we launch your Self Assessment"
          expect(page).to have_content 'The Big Smoke'
          expect(page).to have_content 'The Big Apple'
        end

        it 'I cannot provide multiple locations with the same name', js: true do
          expect(page).to have_content "First let's add the different branches or locations that you'd like to be able to view separately in your results."
          fill_in placeholder: "London", with: 'The Big Smoke'
          click_link 'Add'
          fill_in placeholder: "London", currently_with: "", with: 'The Big Smoke'
          click_button 'Continue'
          expect(page).to have_text('The Big Smoke').once
        end

        it 'I can edit a location' do
          fill_in placeholder: "London", with: 'The Big Smoke'
          click_button 'Continue'
          expect(page).to have_content "Let's just check everything is correct before we launch your Self Assessment"
          expect(page).to have_content 'The Big Smoke'
          click_link 'Edit'
          fill_in placeholder: "London", with: 'The Big Apple'
          click_button 'Continue'
          expect(page).to have_content "Let's just check everything is correct before we launch your Self Assessment"
          expect(page).to have_content 'The Big Apple'
        end

        it "I am told if I don't provied any locations" do
          click_button 'Continue'
          expect(page).to have_content "You wanted to view the results by office location, but you haven't added any locations here."
          expect(page).to have_content "First let's add the different branches or locations that you'd like to be able to view separately in your results."
        end

        it 'I can delete a location', js: true do
          fill_in placeholder: "London", with: 'The Big Smoke'
          click_link 'Add'
          fill_in placeholder: "London", currently_with: "", with: 'The Big Apple'
          click_button 'Continue'
          expect(page).to have_content "Let's just check everything is correct before we launch your Self Assessment"
          expect(page).to have_content 'The Big Smoke'
          click_link 'Edit'
          first(:link, 'Delete').click
          click_button 'Continue'
          expect(page).to have_content "Let's just check everything is correct before we launch your Self Assessment"
          expect(page).to_not have_content 'The Big Smoke'
          expect(page).to have_content 'The Big Apple'
        end
      end

      context 'and entering information about departments' do
        before do
          sign_in user
          # First we need to launch the assessment
          visit '/assessments/new'
          choose 'locations_no'
          choose 'departments_yes'
          click_button 'Continue'
        end

        it 'I can provide multiple departments', js: true do
          expect(page).to have_content "First let's add the different departments that you'd like to be able to view separately in your results."
          fill_in placeholder: "Marketing", with: 'Finance'
          click_link 'Add'
          fill_in placeholder: "Marketing", currently_with: "", with: 'Sales'
          click_button 'Continue'
          expect(page).to have_content "Let's just check everything is correct before we launch your Self Assessment"
          expect(page).to have_content 'Finance'
          expect(page).to have_content 'Sales'
        end

        it 'I cannot provide multiple departments with the same name', js: true do
          expect(page).to have_content "First let's add the different departments that you'd like to be able to view separately in your results."
          fill_in placeholder: "Marketing", with: 'Finance'
          click_link 'Add'
          fill_in placeholder: "Marketing", currently_with: "", with: 'Finance'
          click_button 'Continue'
          expect(page).to have_text('Finance').once
        end

        it 'I can edit a department name' do
          fill_in placeholder: "Marketing", with: 'Finance'
          click_button 'Continue'
          expect(page).to have_content "Let's just check everything is correct before we launch your Self Assessment"
          expect(page).to have_content 'Finance'
          click_link 'Edit'
          fill_in placeholder: "Marketing", with: 'Sales'
          click_button 'Continue'
          expect(page).to have_content "Let's just check everything is correct before we launch your Self Assessment"
          expect(page).to have_content 'Sales'
        end

        it "I am told if I don't provied any locations" do
          click_button 'Continue'
          expect(page).to have_content "You wanted to view the results by department, but you haven't added any departments here."
          expect(page).to have_content "First let's add the different departments that you'd like to be able to view separately in your results."
        end

        it 'I can delete a department', js: true do
          fill_in placeholder: "Marketing", with: 'Finance'
          click_link 'Add'
          fill_in placeholder: "Marketing", currently_with: "", with: 'Sales'
          click_button 'Continue'
          expect(page).to have_content "Let's just check everything is correct before we launch your Self Assessment"
          expect(page).to have_content 'Finance'
          expect(page).to have_content 'Sales'
          click_link 'Edit'
          sleep 5
          first(:link, 'Delete').click
          sleep 5
          click_button 'Continue'
          expect(page).to have_content "Let's just check everything is correct before we launch your Self Assessment"
          expect(page).to_not have_content 'Finance'
          expect(page).to have_content 'Sales'
        end
      end
    end

    before do
      sign_in user
      # First we need to launch the assessment
      visit '/assessments/new'
      choose 'locations_no'
      choose 'departments_no'
      click_button 'Continue'
      click_link 'Launch self assessment'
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
        expect(page).to have_content("Don't know")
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

end
