# can be edited for schools
require 'rails_helper'

RSpec.describe 'Providing organisation filters', type: :feature, js: true do
  let(:user) { FactoryBot.create :user, :confirmed }
  let!(:section) { FactoryBot.create(:section, :representative, :with_questions, number: 1) }
  let!(:section_2) { FactoryBot.create(:section, :representative, :with_questions, number: 2) }
  let!(:organisation) { FactoryBot.create :organisation, owner: user }
  let!(:assessment) { FactoryBot.create :assessment, :setting_up, organisation: organisation }
  let!(:country) { create :country }

  let(:organisation_name) { FFaker::Company.name }
  let(:gender_pay_gap) { 0 }
  let(:reason_for_signup) { FFaker::Company.catch_phrase }
  let(:location) { user.reload.owner_of.assessments.first.locations.first }
  let(:location2) { user.reload.owner_of.assessments.first.locations.second }
  before do
    organisation.update!(has_locations: true)
    sign_in_and_otp user
    visit edit_assessment_path(assessment)
  end

  context 'when entering information about locations' do
    before do
      click_button 'Continue'
    end

    it 'I can provide multiple locations' do
      expect(page).to have_content "Let's add the different settings that you'd like to be able to view separately in your results."
      add_two_locations
      click_button 'Continue'
      add_two_representatives
      click_button 'Final check'
      expect(page).to have_content "Let's just check everything is correct before we launch your Self Assessment"
      expect(page).to have_content 'The Big Smoke'
      expect(page).to have_content 'The Big Apple'
    end

    it 'I cannot provide multiple locations with the same name' do
      expect(page).to have_content "Let's add the different settings that you'd like to be able to view separately in your results."
      within '.dynamic-fields-container:nth-of-type(1)' do
        fill_in placeholder: 'e.g. Setting name', with: 'The Big Smoke'
        select country.name
      end
      click_link 'Add'
      within '.dynamic-fields-container:nth-of-type(2)' do
        fill_in placeholder: 'e.g. Setting name', currently_with: '', with: 'The Big Smoke'
        select country.name
      end
      click_button 'Continue'
      expect(page).to have_text("You've provided multiple settings with the same name.")
      first("input[placeholder='e.g. Setting name']").fill_in with: 'The Big Apple'
      click_button 'Continue'
      add_two_representatives
      click_button 'Final check'
      expect(page).to have_content "Let's just check everything is correct before we launch your Self Assessment"
      # MATs need to have champions, so we would see location twice, once with settings and once with champions.
      expect(page).to have_text('The Big Smoke').twice
    end

    it 'I can edit a location' do
      fill_in placeholder: 'e.g. Setting name', with: 'The Big Smoke'
      select country.name
      click_button 'Continue'
      fill_in "locations[#{location.id}][name]", with: 'GEC'
      fill_in "locations[#{location.id}][email]", with: 'test@GEC.com'
      click_button 'Final check'
      expect(page).to have_content "Let's just check everything is correct before we launch your Self Assessment"
      expect(page).to have_content 'The Big Smoke'
      within '#test-locations' do
        click_link 'Edit'
      end
      fill_in placeholder: 'e.g. Setting name', with: 'The Big Apple'
      click_button 'Continue'
      fill_in "Name", with: 'GEC'
      fill_in "Email", with: 'test@GEC.com'
      click_button 'Final check'
      expect(page).to have_content "Let's just check everything is correct before we launch your Self Assessment"
      expect(page).to have_content 'The Big Apple'
    end

    it "I am told if I don't provide any locations" do
      expect(page).to have_content "Let's add the different settings that you'd like to be able to view separately in your results."
      click_button 'Continue'
      expect(page).to have_content "You need to provide the names of your settings below"
      expect(page).to have_content "Let's add the different settings that you'd like to be able to view separately in your results."
    end

    it 'I can delete a location' do
      add_two_locations
      click_button 'Continue'
      add_two_representatives
      click_button 'Final check'
      expect(page).to have_content "Let's just check everything is correct before we launch your Self Assessment"
      expect(page).to have_content 'The Big Smoke'
      within '#test-locations' do
        click_link 'Edit'
      end
      first(:link, 'Delete').click
      click_button 'Continue'
      fill_in "Name", with: 'GEC'
      fill_in "Email", with: 'test@GEC.com'
      click_button 'Final check'
      expect(page).to have_content "Let's just check everything is correct before we launch your Self Assessment"
      expect(page).to_not have_content 'The Big Smoke'
      expect(page).to have_content 'The Big Apple'
    end
  end

  context 'when entering information about groups' do
    before do
      organisation.update!(has_locations: false)
      page.find('#test-has_departments').click
      click_button 'Continue'
    end

    it 'I can provide multiple groups' do
      expect(page).to have_content "First let's add the different staff groups that you'd like to be able to view separately in your results."
      fill_in placeholder: 'e.g. Middle management', with: 'Finance'
      click_link 'Add'
      fill_in placeholder: 'e.g. Middle management', currently_with: '', with: 'Sales'
      click_button 'Continue'
      expect(page).to have_content "Let's just check everything is correct before we launch your Self Assessment"
      expect(page).to have_content 'Finance'
      expect(page).to have_content 'Sales'
    end

    it 'I cannot provide multiple groups with the same name' do
      expect(page).to have_content "First let's add the different staff groups that you'd like to be able to view separately in your results."
      fill_in placeholder: 'e.g. Middle management', with: 'Finance'
      click_link 'Add'
      fill_in placeholder: 'e.g. Middle management', currently_with: '', with: 'Finance'
      click_button 'Continue'
      expect(page).to have_text("You've provided multiple departments with the same name.")
      first("input[placeholder='e.g. Middle management']").fill_in with: 'Sales'
      click_button 'Continue'
      expect(page).to have_content "Let's just check everything is correct before we launch your Self Assessment"
      expect(page).to have_text('Finance').once
      expect(page).to have_text('Sales').once
    end

    it 'I can edit a group name' do
      fill_in placeholder: 'e.g. Middle management', with: 'Finance'
      click_button 'Continue'
      expect(page).to have_content "Let's just check everything is correct before we launch your Self Assessment"
      expect(page).to have_content 'Finance'
      click_link 'Edit'
      fill_in placeholder: 'e.g. Middle management', with: 'Sales'
      click_button 'Continue'
      expect(page).to have_content "Let's just check everything is correct before we launch your Self Assessment"
      expect(page).to have_content 'Sales'
    end

    it "I am told if I don't provide any group" do
      expect(page).to have_content "First let's add the different staff groups that you'd like to be able to view separately in your results."
      click_button 'Continue'
      expect(page).to have_content "You wanted to view the results by department, but you haven't added any departments here."
      expect(page).to have_content "First let's add the different staff groups that you'd like to be able to view separately in your results."
    end

    it 'I can delete a group' do
      fill_in placeholder: 'e.g. Middle management', with: 'Finance'
      click_link 'Add'
      fill_in placeholder: 'e.g. Middle management', currently_with: '', with: 'Sales'
      click_button 'Continue'
      expect(page).to have_content "Let's just check everything is correct before we launch your Self Assessment"
      expect(page).to have_content 'Finance'
      expect(page).to have_content 'Sales'
      click_link 'Edit'
      first(:link, 'Delete').click
      click_button 'Continue'
      expect(page).to have_content "Let's just check everything is correct before we launch your Self Assessment"
      expect(page).to_not have_content 'Finance'
      expect(page).to have_content 'Sales'
    end
  end

  context 'when entering information about both locations and departments' do
    before do
      organisation.update!(has_locations: true)
      page.find('#test-has_departments').click
      click_button 'Continue'
    end

    it 'I can provide multiple locations and then multiple departments' do
      expect(page).to have_content "Let's add the different settings that you'd like to be able to view separately in your results."
      add_two_locations
      click_button 'Continue'
      expect(page).to have_content "First let's add the different staff groups that you'd like to be able to view separately in your results."
      fill_in placeholder: 'e.g. Middle management', with: 'Finance'
      click_link 'Add'
      fill_in placeholder: 'e.g. Middle management', currently_with: '', with: 'Sales'
      click_button 'Continue'
      add_two_representatives
      click_button 'Final check'
      expect(page).to have_content "Let's just check everything is correct before we launch your Self Assessment"
      expect(page).to have_content 'The Big Smoke'
      expect(page).to have_content 'The Big Apple'
      expect(page).to have_content 'Finance'
      expect(page).to have_content 'Sales'
    end
  end

  private

    def add_two_locations
      within '.dynamic-fields-container:nth-of-type(1)' do
        fill_in placeholder: 'e.g. Setting name', with: 'The Big Smoke'
        select country.name
      end
      click_link 'Add'
      within '.dynamic-fields-container:nth-of-type(2)' do
        fill_in placeholder: 'e.g. Setting name', currently_with: '', with: 'The Big Apple'
        select country.name
      end
    end

    def add_two_representatives
      fill_in "locations[#{location.id}][name]", with: 'GEC'
      fill_in "locations[#{location.id}][email]", with: 'test@GEC.com'

      fill_in "locations[#{location2.id}][name]", with: 'GEC2'
      fill_in "locations[#{location2.id}][email]", with: 'test2@GEC.com'
    end

end
