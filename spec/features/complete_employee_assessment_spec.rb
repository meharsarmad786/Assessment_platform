require 'rails_helper'

RSpec.describe 'Completing the Employee Assessment' do
  let!(:submission) { FactoryBot.create :submission, :employee }

  context 'with a new employee' do
    let(:email) { FFaker::Internet.email }
    let(:assessment) { create(:assessment, :employee_assessment_launched) }
    let(:school_assessment) { create(:assessment, :employee_assessment_launched) }
    let(:organisation) { assessment.organisation }
    let!(:section) { FactoryBot.create(:section, :business_employee, :with_questions, number: 1, survey: assessment.employee_survey) }
    let!(:section_2) { FactoryBot.create(:section, :with_questions, number: 2, survey: section.survey) }
    let!(:school_section) { FactoryBot.create :section, :school_employee, :with_questions, number: 1, survey: school_assessment.employee_survey }

    # DB setup order is important in these tests, but the starting journey is
    # the same.
    def get_started(org = organisation)
      # Make a token. One day I'd like this test to cover the magic link
      # journey but I'm just trying to fix the existing tests for now. We'll
      # need to be able to read emails from tests and stuff and that's gonna
      # take time, and it's 4:30pm on a Friday.
      #
      # At least I've simulated the arrival.
      token = MagicLink.for(email, org)
      visit employees_sign_in_path(token: token)
      click_link "Let's do this!"
    end

    # Strictly speaking this should check it's assigned, too. You'd have to
    # go all the way through, get to the other end, and check the results, to
    # be a really good feature test.
    #
    # Please don't ask me to do that.
    context 'if the organisation has a location' do
      let!(:location) { create(:location, assessment: assessment) }

      before { get_started }

      scenario 'the user is prompted to choose a location' do
        expect(page).to have_text('please choose your location')

        select location.name, from: 'location'
        click_button 'Start assessment'
        expect(page).to have_content section.questions.first.title
      end

      scenario 'the user can choose not to submit a location' do
        expect(page).to have_text('please choose your location')
        click_button 'Start assessment'
        expect(page).to have_content section.questions.first.title
      end
    end

    context 'if the organisation has a department' do
      let!(:department) { create(:department, assessment: assessment) }

      before { get_started }

      scenario 'the user is prompted to choose a department' do
        expect(page).to have_text('please choose your department')

        select department.name, from: 'department'
        click_button 'Start assessment'
        expect(page).to have_content section.questions.first.title
      end

      scenario 'the user can choose not to submit a department' do
        expect(page).to have_text('please choose your department')
        click_button 'Start assessment'
        expect(page).to have_content section.questions.first.title
      end
    end

    context 'if the organisation is a school' do
      before do
        school_assessment.organisation.update(organisation_type: :school)
        get_started(school_assessment.organisation)
      end

      it 'shows the employee the correct questions' do
        expect(page).to have_content school_section.questions.first.title
        expect(page).to have_content school_section.lead
        expect(page).to_not have_content section.lead
      end
    end

    context 'when the question has some help text' do
      let(:help_text) { FFaker::Lorem.phrase }

      before do
        section.questions.first.update(help: help_text)
        get_started
      end

      it 'can view the help text', js: true do
        expect(page).to have_content section.questions.first.title
        find("#test-help-#{section.questions.first.id}").click
        expect(page).to have_content help_text
      end
    end

    context 'if the organisation has no location or departments' do
      before do
        get_started
        assessment.update!(country: create(:country))
      end

      context "if the user doesn't complete the form" do
        scenario 'the user is prompted to complete the form' do
          click_button 'Continue'
          expect(page).to have_content 'Please complete all the questions'
        end
      end

      context 'if the user partially completes the form' do
        scenario 'the user is prompted to complete the form' do
          expect(page).to have_content section.questions.first.title
          page.choose("answers_#{section.questions.first.id}_value_agree")
          click_button 'Continue'
          expect(page).to have_content section.questions.first.title
          expect(page).to have_content 'Please complete all the questions'
        end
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
            complete_likert_section(section_2)
            click_button 'Continue'
          end

          it 'takes them back to the first incomplete section' do
            expect(page).to have_content section.lead
          end
        end
      end

      context 'if the user completes the form' do
        before do
          complete_likert_section(section)
          click_button 'Continue'
        end

        scenario 'they are taken to the next section' do
          expect(page).to have_content(section_2.lead)
          expect(page).to have_content(section_2.questions.first.title)
        end

        context 'if the user completes the whole assessment' do
          before do
            complete_likert_section(section_2)
            click_button 'Continue'
          end

          scenario 'they are asked for some personal details' do
            expect(page).to have_content 'Before you finish...'
            expect(page).to have_content 'Your organisation wants to see how different groups are affected'
          end

          scenario 'they must fill in all the personal details to finish' do
            choose 'employee_assessment_gender_man'
            click_button 'Confirm and submit assessment'
            expect(page).to_not have_content 'Thank you, you did it!'
            expect(page).to have_content 'Please complete all the questions'
          end

          context 'completing their personal details' do
            context 'for a 2020 survey' do
              before do
                choose 'employee_assessment_sex_man'
                choose 'employee_assessment_gender_man'
                choose 'employee_assessment_ethnic_group_white_british'
                choose 'employee_assessment_sexuality_lgbq'
                choose 'employee_assessment_religion_hindu'
                choose 'employee_assessment_parental_status_carer'
                choose 'employee_assessment_disability_no'
                choose 'employee_assessment_belief_in_equal_opportunities_yes'
              end

              it 'shows them a thank you page' do
                click_button 'Confirm and submit assessment'
                expect(page).to have_content 'Thank you, you did it!'
              end

              context 'if the assessment is closed before they finish submitting' do
                before do
                  assessment.transition_to! :employee_assessment_closed
                end

                scenario 'they are shown an error message' do
                  click_button 'Confirm and submit assessment'
                  expect(page).to have_content 'Sorry, that assessment is unavailable'
                end
              end
            end

            context 'for a 2021 survey' do
              before do
                assessment.employee_survey.update(demographics_version: :v2)
                # refresh the page
                visit current_path
              end

              # We only validate required client side, so make it a JS test
              # to catch any issues with that.
              it 'can fill in all required demographics (skipping optional ones)', js: true do
                choose 'employee_assessment_sex_intersex'
                choose 'employee_assessment_gender_matches_assignment_at_birth'
                choose 'employee_assessment_sexuality_none'
                choose 'employee_assessment_ethnic_group_indigenous'
                choose 'employee_assessment_disability_no'
                choose 'employee_assessment_religion_sikh'
                choose 'employee_assessment_parental_status_parent_or_guardian'
                choose 'employee_assessment_single_parent_yes'
                choose 'employee_assessment_pregnancy_yes'
                choose 'employee_assessment_age_20_39'
                choose 'employee_assessment_socio_economic_status_never_lower'
                click_button 'Confirm and submit assessment'
                expect(page).to have_content "Thank you,\nyou did it!"
                # Check the new demographics actually save; we had a bug where
                # they didn't. Bit of an ugly check but saves closing the
                # assessment and checking results.
                expect(EmployeeAssessment.last.socio_economic_status).to eq('never_lower')
              end

              it 'can fill in optional demographics', js: true do
                choose 'employee_assessment_sex_intersex'
                choose 'employee_assessment_gender_matches_assignment_at_birth'
                choose 'employee_assessment_sexuality_none'
                choose 'employee_assessment_ethnic_group_indigenous'
                choose 'employee_assessment_disability_yes'
                choose 'employee_assessment_disability_declared_yes'
                choose 'employee_assessment_identifies_disability_as_physical'
                choose 'employee_assessment_religion_sikh'
                choose 'employee_assessment_parental_status_parent_or_guardian'
                choose 'employee_assessment_single_parent_yes'
                choose 'employee_assessment_pregnancy_yes'
                choose 'employee_assessment_age_20_39'
                choose 'employee_assessment_socio_economic_status_never_lower'
                click_button 'Confirm and submit assessment'
                expect(page).to have_content "Thank you,\nyou did it!"

                ## Checking optional ones actually came through
                expect(EmployeeAssessment.last.disability_declared).to eq('yes')
                expect(EmployeeAssessment.last.identifies_disability_as).to eq('physical')
                expect(EmployeeAssessment.last.single_parent).to eq('yes')
                expect(EmployeeAssessment.last.pregnancy).to eq('yes')
              end

              describe 'hidden demographics', focus: true do
                # Hide them _all_. This may seem extreme but we had an issue
                # where just _one_ demographic, if hidden, didn't work properly.
                # So this will help us catch anything like that.
                let(:hidden_demographics) do
                  EmployeeAssessment.demographics_by_version('v2').keys -
                    EmployeeAssessment.optional_v2_demographics
                end

                let(:country) { create :country, hidden_demographics: hidden_demographics }

                context 'if the assessment is in a country with hidden demographics' do
                  before do
                    assessment.update(country: country)
                    # Refresh
                    visit current_path
                  end

                  it 'lets you submit & marks as prefer not to say' do
                    click_button 'Confirm and submit assessment'
                    expect(page).to have_text 'Thank you, you did it!'

                    assessment = EmployeeAssessment.last

                    hidden_demographics.each do |demo|
                      expect(assessment.send(demo)).to eq('prefer_not_to_say')
                    end
                  end
                end

                context 'if the submission belongs to a location in another country' do
                  let(:location) { create :location, country: country }

                  before do
                    # Being a bit sneaky here.
                    EmployeeAssessment.last.submission.update(location: location)

                    # Refresh
                    visit current_path
                  end

                  it 'lets you submit & marks as prefer not to say' do
                    click_button 'Confirm and submit assessment'
                    expect(page).to have_text 'Thank you, you did it!'

                    assessment = EmployeeAssessment.last

                    hidden_demographics.each do |demo|
                      expect(assessment.send(demo)).to eq('prefer_not_to_say')
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end
end
