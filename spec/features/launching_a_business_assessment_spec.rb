require 'rails_helper'

RSpec.feature "Launching a business assessment", type: :feature do
  let(:user) { FactoryBot.create :user, :confirmed }
  let!(:organisation) { FactoryBot.create :organisation, owner: user}
  let!(:assessment) { FactoryBot.create :assessment, :paid, organisation: organisation}

  context 'as a confirmed user' do
    before do
      sign_in user
      visit edit_assessment_path(assessment)
    end

    context 'with an assessment already in progress' do
      let!(:assessment) { FactoryBot.create :assessment, :self_assessment_launched, organisation: organisation }

      before do
        assessment.organisation.update!(owner: user)
      end

      it 'does not let the user start another assessment' do
        visit edit_assessment_path(assessment)
        expect(page).to have_content 'You already have an assessment in progress'
      end
    end

    it 'choosing not to add locations or departments takes you to the final check page' do
      expect(page).to have_content 'Purchase assessment'
      choose 'locations_no'
      choose 'departments_no'
      click_button 'Continue'
      expect(page).to have_content "Let's just check everything is correct before we launch your Self Assessment"
    end

    it 'works, and takes you back to the dashboard' do
      choose 'locations_no'
      choose 'departments_no'
      click_button 'Continue'
      click_link 'Launch self assessment'
      expect(page).to have_content "Welcome"
    end

    it 'can return to finish setting up an abandoned assessment' do
      choose 'locations_no'
      choose 'departments_no'
      click_button 'Continue'
      visit '/'
      click_link 'Start assessment'
      choose 'locations_no'
      choose 'departments_no'
      click_button 'Continue'
      click_link 'Launch self assessment'
      expect(page).to have_content "Welcome"
    end

    context 'choosing to add locations' do
      before do
        choose 'locations_yes'
        choose 'departments_no'
        click_button 'Continue'
      end

      it "I am told if I don't provide any locations" do
        click_button 'Continue'
        expect(page).to have_content "You wanted to view the results by office location, but you haven't added any locations here."
        expect(page).to have_content "First let's add the different branches or office locations that you'd like to be able to view separately in your results."
      end

      it 'I then must choose my reps' do
        fill_in placeholder: "e.g. London", with: 'The Big Smoke'
        click_button 'Continue'
        expect(page).to have_content "Now let's think about completing the Self Assessment"
      end

      it 'I can provide multiple locations', js: true do
        expect(page).to have_content "First let's add the different branches or office locations that you'd like to be able to view separately in your results."
        fill_in placeholder: "e.g. London", with: 'The Big Smoke'
        click_link 'Add'
        fill_in placeholder: "e.g. London", currently_with: "", with: 'The Big Apple'
        click_button 'Continue'
        # Skip adding reps
        expect(page).to have_content "Now let's think about completing the Self Assessment"
        choose 'representatives_no'
        click_button 'Final check'
        expect(page).to have_content "Let's just check everything is correct before we launch your Self Assessment"
        expect(page).to have_content 'The Big Smoke'
        expect(page).to have_content 'The Big Apple'
        click_link 'Launch self assessment'
        expect(page).to have_content 'Successfully launched assessment'
      end

      it 'I cannot provide multiple locations with the same name', js: true do
        expect(page).to have_content "First let's add the different branches or office locations that you'd like to be able to view separately in your results."
        fill_in placeholder: "e.g. London", with: 'The Big Smoke'
        click_link 'Add'
        fill_in placeholder: "e.g. London", currently_with: "", with: 'The Big Smoke'
        click_button 'Continue'
        expect(page).to have_text("You've provided multiple locations with the same name.")
        first("input[placeholder='e.g. London']").fill_in with: 'The Big Apple'
        click_button 'Continue'
        # Skip adding reps
        choose 'representatives_no'
        click_button 'Final check'
        expect(page).to have_text('The Big Smoke').once
      end

      it 'I can edit a location', js: true do
        fill_in placeholder: "e.g. London", with: 'The Big Smoke'
        click_button 'Continue'
        # Skip adding reps
        choose 'representatives_no'
        click_button 'Final check'
        expect(page).to have_content "Let's just check everything is correct before we launch your Self Assessment"
        expect(page).to have_content 'The Big Smoke'
        click_link 'Edit'
        fill_in placeholder: "e.g. London", with: 'The Big Apple'
        click_button 'Continue'
        # Skip adding reps
        choose 'representatives_no'
        click_button 'Final check'
        expect(page).to have_content "Let's just check everything is correct before we launch your Self Assessment"
        expect(page).to have_content 'The Big Apple'
      end

      it 'I can delete a location', js: true do
        fill_in placeholder: "e.g. London", with: 'The Big Smoke'
        click_link 'Add'
        fill_in placeholder: "e.g. London", currently_with: "", with: 'The Big Apple'
        click_button 'Continue'
        # Skip adding reps
        choose 'representatives_no'
        click_button 'Final check'
        expect(page).to have_content "Let's just check everything is correct before we launch your Self Assessment"
        expect(page).to have_content 'The Big Smoke'
        click_link 'Edit'
        first(:link, 'Delete').click
        click_button 'Continue'
        # Skip adding reps
        choose 'representatives_no'
        click_button 'Final check'
        expect(page).to have_content "Let's just check everything is correct before we launch your Self Assessment"
        expect(page).to_not have_content 'The Big Smoke'
        expect(page).to have_content 'The Big Apple'
      end
    end
  end

  context 'not signed in' do
    it 'does not work' do
      visit edit_assessment_path(assessment)
      expect(page).to_not have_content 'Purchase assessment'
      expect(page).to have_content 'You need to sign in'
    end
  end
end
