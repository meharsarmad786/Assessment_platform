require 'rails_helper'

RSpec.describe 'Filling out a self-assessment', type: :feature do
  let!(:school_section) { FactoryBot.create(:section, :school_representative, :with_questions, number: 1)}
  let!(:section) { FactoryBot.create(:section, :business_representative, :with_questions, number: 1)}
  let!(:section_2) { FactoryBot.create(:section, :business_representative, :with_questions, number: 2, survey: section.survey)}
  let(:user) { FactoryBot.create :user, :confirmed }
  let(:organisation) { FactoryBot.create :organisation, :complete_with_info, owner: user }
  let!(:assessment) { FactoryBot.create :assessment, :self_assessment_launched, representative_survey: section.survey }

  context 'without signing in' do
    scenario 'cannot launch a self assessment' do
      visit '/self_assessments/new'
      expect(page).to have_content 'You need to sign in or sign up before continuing.'
      expect(page).not_to have_content 'Confirm'
    end
  end

  context 'as an organisation owner' do
    before do
      assessment.update(organisation: organisation)
      sign_in user
      visit '/'
    end

    context 'for a school' do

      before do
        organisation.update(organisation_type: :school)
        assessment.representative_survey = school_section.survey
        visit '/'
        click_link 'Complete Self Assessment'
      end

      it 'shows me the correct questions' do
        expect(page).to have_content "Setting self assessment"

        expect(page).to have_content school_section.questions.first.title
        expect(page).to have_content school_section.lead
        expect(page).to_not have_content section.lead
      end
    end

    context 'when a question has some help text' do
      let(:help_text) { FFaker::Lorem.phrase }

      before do
        section.questions.first.update(help: help_text)
        visit '/'
        click_link 'Complete Self Assessment'
      end

      it 'can view the help text', js: true do
        expect(page).to have_content section.questions.first.title
        find("#test-help-#{section.questions.first.id}").click
        expect(page).to have_content help_text
      end
    end

    context 'without locations' do
      before do
        click_link 'Complete Self Assessment'
      end

      it 'shows me a section' do
        expect(page).to have_content "Employer self assessment"

        expect(page).to have_content section.lead
        expect(page).to have_content('Yes')
        expect(page).to have_content('In progress')
        expect(page).to have_content('No')
        expect(page).to have_content("I don't know")
      end

      context 'using the navigation to go to a different section' do
        before do
          click_link '2'
        end

        it 'works' do
          expect(page).to have_content section_2.lead
        end

        context 'if the user completes the final section' do
          before do
            complete_self_assessment_section(section_2)
            click_button 'Submit Assessment'
          end

          it 'takes them back to the first incomplete section' do
            expect(page).to have_content section.lead
          end
        end
      end

      context 'if the user completes the self-assessement' do
        before do
          complete_self_assessment_section(section)
          click_button 'Next'
          complete_self_assessment_section(section_2)
          click_button 'Submit Assessment'
        end

        scenario 'they are taken to the dashboard and shown a thank you message' do
          expect(page).to have_content 'Thank you for completing your Self Assessment'
          expect(page).to have_current_path root_path
        end

        it 'closes the self-assessment phase automatically' do
          expect(page).to have_link 'View full results'
        end
      end
    end

    context 'with locations' do
      let!(:locations) { FactoryBot.create_list :location, 5, :with_representative, organisation: assessment.organisation }

      context 'as a rep' do
        before do
          locations.first.update(representative: user)
          visit '/'
        end

        it 'can see the location self-assessment widget on the dashboard' do
          expect(page).to have_content "#{locations.first.name} Self Assessment"
        end

        context 'if the organisation information is complete' do
          before do
            assessment.organisation.update(name: FFaker::Company.name, industry:Industry.names.sample, reason_for_signup: FFaker::Company.catch_phrase)
          end

          it 'works' do
            click_link "Complete Self Assessment"
            complete_self_assessment_section(section)
            click_button 'Next'
            complete_self_assessment_section(section_2)
            click_button 'Submit Assessment'
            expect(page).to have_current_path root_path
            expect(page).to have_content 'Thank you for completing your Self Assessment'
            expect(page).to_not have_content "#{locations.first.name} Self Assessment"
          end

          context 'repping for two locations' do
            before do
              locations.second.update(representative: user)
              visit '/'
            end

            it 'can see two widgets on the dashboard' do
              expect(page).to have_content "#{locations.first.name} Self Assessment"
              expect(page).to have_content "#{locations.second.name} Self Assessment"
            end

            context 'filling out both self-assessments' do
              it 'works' do
                within("#test-self-assessment-#{locations.first.id}") do
                  click_link("Complete Self Assessment")
                end
                complete_self_assessment_section(section)
                click_button 'Next'
                complete_self_assessment_section(section_2)
                click_button 'Submit Assessment'
                expect(page).to have_content 'Thank you for completing your Self Assessment'
                expect(page).to_not have_content "#{locations.first.name} Self Assessment"
                expect(page).to have_content "#{locations.second.name} Self Assessment"
                click_link("Complete Self Assessment")
                complete_self_assessment_section(section)
                click_button 'Next'
                complete_self_assessment_section(section_2)
                click_button 'Submit Assessment'
                expect(page).to_not have_content "#{locations.first.name} Self Assessment"
                expect(page).to_not have_content "#{locations.second.name} Self Assessment"
              end
            end
          end
        end
      end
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

    it 'can see the self-assessment widget on the dashboard' do
      expect(page).to have_content "#{rep.representative_for.first.name} Self Assessment"
    end

    context 'completing the self assessment' do
      before do
        click_link "Complete Self Assessment"
        complete_self_assessment_section(section)
        click_button 'Next'
        complete_self_assessment_section(section_2)
        click_button 'Submit Assessment'
      end

      it 'works' do
        expect(page).to have_current_path root_path
        expect(page).to have_content 'Thank you for completing your Self Assessment'
      end

      it 'removes the location self-assessment widget from the dashboard' do
        expect(page).to have_current_path root_path
        expect(page).to_not have_content "#{locations.first.name} Self Assessment"
      end
    end

    context 'for two locations' do
      before do
        locations.second.update(representative: rep)
        visit '/'
      end

      it 'can see two widgets on the dashboard' do
        expect(page).to have_content "#{locations.first.name} Self Assessment"
        expect(page).to have_content "#{locations.second.name} Self Assessment"
      end

      context 'filling out both self-assessments' do
        it 'works' do
          within("#test-self-assessment-#{locations.first.id}") do
            click_link("Complete Self Assessment")
          end
          complete_self_assessment_section(section)
          click_button 'Next'
          complete_self_assessment_section(section_2)
          click_button 'Submit Assessment'
          expect(page).to have_content 'Thank you for completing your Self Assessment'
          expect(page).to_not have_content "#{locations.first.name} Self Assessment"
          expect(page).to have_content "#{locations.second.name} Self Assessment"
          click_link("Complete Self Assessment")
          complete_self_assessment_section(section)
          click_button 'Next'
          complete_self_assessment_section(section_2)
          click_button 'Submit Assessment'
          expect(page).to_not have_content "#{locations.first.name} Self Assessment"
          expect(page).to_not have_content "#{locations.second.name} Self Assessment"
        end
      end
    end
  end

end
