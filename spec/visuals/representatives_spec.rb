# can update with champion
# require 'rails_helper'

# RSpec.describe 'Representatives', :js, :visual, type: :feature do
#   let!(:country) { create :country }
#   let(:city) { FFaker::Address.city }
#   let!(:organisation) { FactoryBot.create :organisation, :school, school_type: 'multi_academy_trust' }
#   let(:user) { organisation.owner }
#   let!(:assessment) { FactoryBot.create :assessment, :setting_up, organisation: organisation }

#   let(:name) { FFaker::Name.name }
#   let(:email) { FFaker::Internet.email }
#   let(:location) { user.reload.owner_of.assessments.first.locations.first }

#   before do
#     sign_in_and_otp user
#     visit edit_assessment_path(assessment)
#     locations_checkbox = page.find('.swanky-switch', match: :first)
#     locations_checkbox.click
#     click_button 'Continue'
#     fill_in placeholder: 'e.g. Setting name', with: 'Setting 1'
#     select country.name
#     click_button 'Continue'
#     page.find('#test-representatives-yes').click
#     fill_in "locations[#{location.id}][name]", with: name
#     fill_in "locations[#{location.id}][email]", with: email
#     click_button 'Final check'
#   end

#   scenario 'having added a representative' do
#     expect(page).to have_content "Let's just check everything is correct before we launch your Self Assessment"
#     page.percy_snapshot page, name: 'Having added a champion'
#   end

#   scenario 'A dashboard after launching an assessment with a rep' do
#     click_link 'Confirm'
#     expect(page).to have_content 'Here you can see how your champions are getting on with completing the Self Assessment.'
#     page.percy_snapshot page, name: 'A dashboard after launching an assessment with a rep'
#   end
# end
