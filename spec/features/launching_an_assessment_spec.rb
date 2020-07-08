require 'rails_helper'

RSpec.feature "Launching an assessment", type: :feature do
  context 'as a confirmed user' do
    let(:user) { FactoryBot.create :user, :confirmed }

    before do
      sign_in user
      visit new_assessment_path
    end

    it 'choosing not to add locations or departments takes you to the final check page' do
      expect(page).to have_content 'Purchase assessment'
      choose 'location_no'
      choose 'departments_no'
      click_button 'Continue'
      expect(page).to have_content "Let's just check everything is correct before we launch your Self Assessment"
    end

    it 'works, and takes you to start a self-assessment' do
      choose 'location_no'
      choose 'departments_no'
      click_button 'Continue'
      click_link 'Launch self assessment'
      expect(page).to have_content "Let's begin with some information about your organisation"
    end

    context 'choosing to add locations' do
      before do
        choose 'location_yes'
        choose 'departments_no'
        click_button 'Continue'
      end

      it "I am told if I don't provide any locations" do
        click_button 'Continue'
        expect(page).to have_content "You wanted to view the results by office location, but you haven't added any locations here."
        expect(page).to have_content "First let's add the different branches or office locations that you'd like to be able to view separately in your results."
      end

      it 'I then must choose my reps' do
        fill_in placeholder: "London", with: 'The Big Smoke'
        click_button 'Continue'
        expect(page).to have_content "Now let's think about completing the Self Assessment"
      end

      it 'I can provide multiple locations', js: true do
        expect(page).to have_content "First let's add the different branches or office locations that you'd like to be able to view separately in your results."
        fill_in placeholder: "London", with: 'The Big Smoke'
        click_link 'Add'
        fill_in placeholder: "London", currently_with: "", with: 'The Big Apple'
        click_button 'Continue'
        # Skip adding reps
        choose 'representatives_no'
        click_button 'Final check'
        expect(page).to have_content "Let's just check everything is correct before we launch your Self Assessment"
        expect(page).to have_content 'The Big Smoke'
        expect(page).to have_content 'The Big Apple'
      end

      it 'I cannot provide multiple locations with the same name', js: true do
        expect(page).to have_content "First let's add the different branches or office locations that you'd like to be able to view separately in your results."
        fill_in placeholder: "London", with: 'The Big Smoke'
        click_link 'Add'
        fill_in placeholder: "London", currently_with: "", with: 'The Big Smoke'
        click_button 'Continue'
        # Skip adding reps
        choose 'representatives_no'
        click_button 'Final check'
        expect(page).to have_text('The Big Smoke').once
      end

      it 'I can edit a location', js: true do
        fill_in placeholder: "London", with: 'The Big Smoke'
        click_button 'Continue'
        # Skip adding reps
        choose 'representatives_no'
        click_button 'Final check'
        expect(page).to have_content "Let's just check everything is correct before we launch your Self Assessment"
        expect(page).to have_content 'The Big Smoke'
        click_link 'Edit'
        fill_in placeholder: "London", with: 'The Big Apple'
        click_button 'Continue'
        # Skip adding reps
        choose 'representatives_no'
        click_button 'Final check'
        expect(page).to have_content "Let's just check everything is correct before we launch your Self Assessment"
        expect(page).to have_content 'The Big Apple'
      end

      it 'I can delete a location', js: true do
        fill_in placeholder: "London", with: 'The Big Smoke'
        click_link 'Add'
        fill_in placeholder: "London", currently_with: "", with: 'The Big Apple'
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

      context 'adding representatives', js: true do
        before do
          fill_in placeholder: "London", with: 'The Big Smoke'
          click_button 'Continue'
        end

        it 'I can choose to complete just one assessment for the whole organisation' do
          choose 'representatives_no'
          click_button 'Final check'
          expect(page).to have_content "Let's just check everything is correct before we launch your Self Assessment"
        end

        context 'choosing to add representatives' do
          let(:name) { FFaker::Name.name }
          let(:email) { FFaker::Internet.email }
          let(:location) { user.reload.owner_of.locations.first }

          it 'works' do
            choose 'representatives_yes'
            fill_in "locations[#{location.id}][name]", with: name
            fill_in "locations[#{location.id}][email]", with: email
            click_button 'Final check'
            expect(page).to have_content "Let's just check everything is correct before we launch your Self Assessment"
            expect(page).to have_content name
            expect(page).to have_content email
          end
        end
      end

    end
  end

  context 'not signed in' do
    it 'does not work' do
      visit new_assessment_path
      expect(page).to_not have_content 'Purchase assessment'
      expect(page).to have_content 'You need to sign in'
    end
  end
end
