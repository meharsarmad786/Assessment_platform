# this can be changed to adding a champion for mat schools
# require 'rails_helper'

# RSpec.feature 'Adding representatives to an assessment', type: :feature, js: true do
#   let(:city) { FFaker::Address.city }
#   let!(:organisation) { FactoryBot.create :organisation, :school }
#   let(:user) { organisation.owner }
#   let!(:assessment) { FactoryBot.create :assessment, :setting_up, organisation: organisation }
#   let!(:country) { create :country }

#   before do
#     sign_in_and_otp user
#     visit edit_assessment_path(assessment)
#     locations_checkbox = page.find('.swanky-switch', match: :first)
#     locations_checkbox.click
#     click_button 'Continue'
#     fill_in placeholder: 'e.g. London', with: city
#     select country.name
#     click_button 'Continue'
#   end

#   context 'if I choose to complete just one assessment for the whole organisation' do
#     before do
#       page.find('#test-representatives-no').click
#       click_button 'Final check'
#     end

#     it 'I can visit the Final check page' do
#       expect(page).to have_content "Let's just check everything is correct before we launch your Self Assessment"
#     end

#     it 'I am not shown any representatives and locations on the dashboard' do
#       click_link 'Confirm'
#       expect(page).to_not have_content 'Here you can see how your representatives are getting on with completing the Self Assessment.'
#     end
#   end

#   context 'choosing to add representatives' do
#     let(:name) { FFaker::Name.name }
#     let(:email) { FFaker::Internet.email }
#     let(:location) { user.reload.owner_of.assessments.first.locations.first }

#     before do
#       page.find('#test-representatives-yes').click
#     end

#     it 'works' do
#       fill_in "locations[#{location.id}][name]", with: name
#       fill_in "locations[#{location.id}][email]", with: email
#       click_button 'Final check'
#       expect(page).to have_content "Let's just check everything is correct before we launch your Self Assessment"
#       within('#test-representatives') do
#         expect(page).to have_content name
#         expect(page).to have_content email
#       end
#     end

#     it 'I can add myself as a representative' do
#       # Users don't provide a name when they first sign up
#       fill_in "locations[#{location.id}][name]", with: name
#       fill_in "locations[#{location.id}][email]", with: user.email
#       click_button 'Final check'
#       expect(page).to have_content "Let's just check everything is correct before we launch your Self Assessment"
#       within('#test-representatives') do
#         expect(page).to have_content name
#         expect(page).to have_content user.email
#       end
#     end

#     context "new rep's email is associated with another org" do
#       let!(:other_organisation) { FactoryBot.create :organisation }
#       let(:email) { other_organisation.owner.email }

#       it 'shows helpful error message' do
#         fill_in "locations[#{location.id}][name]", with: name
#         fill_in "locations[#{location.id}][email]", with: email

#         click_button 'Final check'
#         expect(page).to have_content "#{email} is associated with another organisation."
#         expect(page).to have_content "Now let's think about completing the Self Assessment"
#       end
#     end

#     context 'if I miss off a name & email' do
#       it 'shows an error' do
#         # Force HTML5 validation off; kinda a weird test but we have a nice
#         # defensive controller, we can check it. Could also move this to a
#         # controller spec I guess.
#         page.execute_script <<~JS
#           document.querySelectorAll('form').forEach((form) => {
#             form.noValidate = true;
#           });
#         JS
#         click_button 'Final check'
#         expect(page).to have_text 'Please provide the name and email of one representive for each location'
#       end
#     end

#     context 'editing the representatives' do
#       let(:new_name) { FFaker::Name.name }
#       let(:new_email) { FFaker::Internet.email }

#       before do
#         fill_in "locations[#{location.id}][name]", with: name
#         fill_in "locations[#{location.id}][email]", with: email
#         click_button 'Final check'
#         within('#test-representatives') do
#           click_link 'Edit'
#         end
#       end

#       it 'works' do
#         expect(page).to have_field("locations[#{location.id}][name]", with: name)
#         expect(page).to have_field("locations[#{location.id}][email]", with: email)
#         fill_in "locations[#{location.id}][name]", with: new_name
#         fill_in "locations[#{location.id}][email]", with: new_email
#         click_button 'Final check'
#         expect(page).to have_content new_name
#         expect(page).to have_content new_email
#       end

#       it 'can decide to remove the reps I added' do
#         page.find('#test-representatives-no').click
#         click_button 'Final check'
#         expect(page).to have_content "Let's just check everything is correct before we launch your Self Assessment"
#         expect(page).to_not have_content name
#         expect(page).to_not have_content email
#       end
#     end

#     context 'launching the assessment' do
#       before do
#         fill_in "locations[#{location.id}][name]", with: name
#         fill_in "locations[#{location.id}][email]", with: email
#         click_button 'Final check'
#         Sidekiq::Testing.inline! do
#           click_link 'Confirm'
#           # Wait for page to transition whilst still running Sidekiq inline.
#           expect(page).to have_content 'Your Dashboard'
#         end
#       end

#       it 'redirects me back to the dashboard' do
#         expect(current_path).to eq root_path
#         expect(page).to have_content 'Successfully created account'
#       end

#       it 'I can see the representatives and locations widget on the dashboard' do
#         expect(page).to have_content 'Here you can see how your representatives are getting on with completing the Self Assessment.'
#         expect(page).to have_content name
#         expect(page).to have_content location.name
#         expect(page).to have_content "1\nRepresentative has been invited to complete the assessment"
#         expect(page).to have_content "0\nRepresentatives have completed the assessment and submitted their answers"
#         expect(page).to have_content "0\nRepresentatives are still in progress with their assessment"
#         expect(page).to have_content "1\nRepresentative is still yet to start the assessment"
#       end

#       context 'representatives are invited to confirm their email address' do
#         before do
#           # Sign out the organisation owner
#           sign_out user
#           open_email(email)
#           visit_in_email 'Follow this link'
#           expect(page).to have_content 'Set your password'
#           password = FFaker::Internet.password(15)
#           fill_in 'user_password', with: password
#           fill_in 'user_password_confirmation', with: password
#         end

#         it 'representatives have to set up their password and otp' do
#           click_button 'Set my password'
#           expect(page).to have_content('Upgrade your security')
#           setup_otp
#           expect(page).to have_content 'Your Dashboard'
#           expect(page).to have_content "#{location.name} Self Assessment"
#         end

#         it 'sends event to Mixpanel' do
#           expect {
#             click_button 'Set my password'
#           }.to change { $tracker_log.length }.by 2
#         end

#         it 'sends an event to Mixpanel with the correct data (user role)' do
#           click_button 'Set my password'
#           representative = User.last

#           # Check the event and its properties are correct
#           parsed_event_message = parse_mixpanel_message(:event)
#           expect(parsed_event_message['data']['event']).to eq('Sign up')
#           expect(parsed_event_message['data']['properties'].dig('distinct_id')).to eq("user-#{representative.id}")
#           parsed_event_message_properties = parsed_event_message['data']['properties']
#           expect(parsed_event_message_properties.dig('$email')).to eq(email)
#           expect(parsed_event_message_properties.dig('User role')).to eq('Representative')
#           expect(parsed_event_message_properties.dig('Organisation name')).to eq(representative.organisation.name)
#           expect(parsed_event_message_properties.dig('Organisation type')).to eq(representative.organisation.organisation_type.capitalize)
#         end
#       end
#     end

#     context 'with a representative assigned to two locations' do
#       let!(:second_location) { FactoryBot.create :location, assessment: assessment, temp_representative_name: name, temp_representative_email: email }

#       before do
#         fill_in "locations[#{location.id}][name]", with: name
#         fill_in "locations[#{location.id}][email]", with: email
#         click_button 'Final check'
#       end

#       it 'sends two emails' do
#         Sidekiq::Testing.inline! do
#           click_link 'Confirm'
#           # Wait for page to transition whilst still running Sidekiq inline.
#           expect(page).to have_content 'Your Dashboard', wait: 10
#         end
#         # Sign out the organisation owner
#         sign_out user
#         open_email(email, with_subject: "GEC Self Assessment for #{location.name}")
#         visit_in_email 'Follow this link'
#         expect(page).to have_content 'Set your password'
#         password = FFaker::Internet.password(15)
#         fill_in 'user_password', with: password
#         fill_in 'user_password_confirmation', with: password
#         click_button 'Set my password'
#         expect(page).to have_content('Upgrade your security')
#         setup_otp
#         expect(page).to have_content 'Your Dashboard'
#         expect(page).to have_content "#{location.name} Self Assessment"

#         # Get desktop nav in view
#         resize_to 1440, 900 do
#           click_link 'Sign Out'

#           # Wait for the sign out to actually take (trying to avoid issues
#           # with this test, which seems brittle at times)
#           expect(page).to have_text('Sign In')

#           open_email(email, with_subject: "GEC Self Assessment for #{second_location.name}")
#           visit_in_email 'Follow this link'
#           fill_in 'user_email', with: email
#           fill_in 'user_password', with: password
#           click_button 'Sign in'

#           expect(page).to have_content 'Your Dashboard'
#           expect(page).to have_content "#{location.name} Self Assessment"
#           expect(page).to have_content "#{second_location.name} Self Assessment"
#         end
#       end
#     end

#     context "new rep's email is associated with another org" do
#       before do
#         fill_in "locations[#{location.id}][name]", with: name
#         fill_in "locations[#{location.id}][email]", with: email
#         click_button 'Final check'
#         org = FactoryBot.create :organisation
#         org.owner.update!(email: email)
#       end

#       it 'shows a helpful error message' do
#         click_link 'Confirm'
#         expect(page).to have_content "#{email} is associated with another organisation."
#       end
#     end
#   end
# end
