require 'rails_helper'

RSpec.describe 'Filling out student survey', js: true, type: :feature do
  # Active Survey (student) is required for #launch_student_survey!
  let(:survey) { create :survey, :student }
  let!(:active_student_survey) { ActiveSurvey.create(survey: survey, respondent_type: :student) }

  context 'as a state school' do
    let(:organisation) { create :organisation, :with_student_surveys_enabled }
    let(:assessment) { create :assessment, :employee_assessment_processed, organisation: organisation }

    context 'with student surveys launched' do
      let(:owner) { assessment.organisation.owner }

      before do
        sign_in_and_otp owner
        visit root_path
        expect(page).to have_content('Launch Student Survey')
        click_link 'Launch Survey'
        expect(page).to have_content('You have launched your Student Surveys')
        expect(page).to have_content('Share this link with your students')
        sign_out owner
      end

      it 'students can see a welcome page' do
        visit "/organisations/#{organisation.id}/student_surveys/start"

        expect(page).to have_content('Welcome!')
        expect(page).to have_content('Congratulations! You have been invited to answer the GEC Student Survey')
      end

      context 'when filling out student survey' do
        let(:section) { FactoryBot.create(:section, :student, :with_questions, number: 1) }
        let!(:section_2) { FactoryBot.create(:section, :student, :with_questions, number: 2, survey: section.survey) }

        context 'students see the correct questions' do
          before do
            assessment.student_survey = section.survey
            visit "/organisations/#{organisation.id}/student_surveys/start"
            click_link "Let's go!"
          end

          it 'it works' do
            expect(page).to have_content section.questions.first.title
            expect(page).to have_content section.lead
            expect(page).to_not have_content section_2.lead
          end

          context 'when a question has some help text' do
            let(:help_text) { FFaker::Lorem.phrase }

            before do
              section.questions.first.update(help: help_text)
              visit "/organisations/#{organisation.id}/student_surveys/start"
              click_link "Let's go!"
            end

            it 'can view the help text' do
              expect(page).to have_content section.questions.first.title
              find("#test-help-#{section.questions.first.id}").click
              expect(page).to have_content help_text
            end

            context 'using the navigation to go to a different section' do
              context 'when not all questions are answered for the current section' do
                before do
                  expect(page).to have_content section.lead
                  click_button 'Continue'
                end

                it 'they are prompted to complete all the questions first' do
                  # required questions have red asterisks
                  expect(page).to have_content "#{section.questions.first.title} *"
                  expect(page).to have_content 'Please complete all the questions'
                end

                context 'using navigation to go to a different section' do
                  before do
                    click_link '2'
                  end

                  it 'works' do
                    expect(page).to have_content section_2.lead
                  end

                  context 'if the user completes the final section' do
                    before do
                      complete_student_survey_section(section_2)
                      click_button 'Continue'
                    end

                    it 'takes them back to the first incomplete section' do
                      expect(page).to have_content section.lead
                    end
                  end
                end
              end
            end

            context 'when all questions are answered for the current section' do
              before do
                expect(page).to have_content section.lead
                complete_student_survey_section(section)
                click_button 'Continue'
              end

              it 'they are taken to the next section' do
                expect(page).to have_content section_2.lead
              end
            end
          end
        end

        context 'when filling out personal details' do
          # Country is required to determine hidden_demographics
          let(:country) { create :country }
          before do
            assessment.update(country: country)
            assessment.student_survey = section.survey
            visit "/organisations/#{organisation.id}/student_surveys/start"
            click_link "Let's go!"
            expect(page).to have_content section.lead
            complete_student_survey_section(section)
            click_button 'Continue'
            expect(page).to have_content section_2.lead
            complete_student_survey_section(section_2)
            click_button 'Continue'
          end

          it 'students are asked for some personal details' do
            expect(page).to have_content 'Before you finish...'
            expect(page).to have_content 'We know that there is no-one more you-er than you...'
          end

          # Turned off JavaScript to test a flash message instead of a pop-up
          it 'students must fill in all personal details', js: false do
            choose 'student_survey_sex_boy'

            click_button 'Confirm and submit assessment'
            expect(page).to_not have_content 'Thank you, you did it!'
            expect(page).to have_content 'Please complete all the question'
          end

          it 'can fill in all required demographics' do
            choose 'student_survey_sex_boy'
            choose 'student_survey_ethnic_group_other_arab'
            choose 'student_survey_identifies_disability_as_physical'
            choose 'student_survey_religion_none'
            choose 'student_survey_age_group_group_a'
            choose 'student_survey_parental_status_carer'
            choose 'student_survey_single_parent_yes'
            choose 'student_survey_socio_economic_status_never_lower'

            click_button 'Confirm and submit assessment'
            expect(page).to have_content "Thank you,\nyou did it!"
            # Check the new demographics actually save; we had a bug where
            # they didn't. Bit of an ugly check but saves closing the
            # assessment and checking results.
            expect(StudentSurvey.last.socio_economic_status).to eq('never_lower')
          end

          describe 'hidden demographics' do
            # Hide them _all_. This may seem extreme but we had an issue
            # where just _one_ demographic, if hidden, didn't work properly.
            # So this will help us catch anything like that.
            let(:hidden_demographics) { StaffSurvey.demographics_required.keys }

            context 'if the assessment is in a country with hidden demographics' do
              before do
                country.update(hidden_demographics: hidden_demographics)
                # Refresh
                visit current_path
              end

              it 'lets you submit & marks answers as prefer not to say' do
                click_button 'Confirm and submit assessment'
                expect(page).to have_content "Thank you,\nyou did it!"

                student_survey = StudentSurvey.last
                expect(student_survey.sex).to eq 'prefer_not_to_say'
                expect(student_survey.ethnic_group).to eq 'prefer_not_to_say'
                expect(student_survey.identifies_disability_as).to eq 'prefer_not_to_say'
                expect(student_survey.religion).to eq 'prefer_not_to_say'
                expect(student_survey.age_group).to eq 'prefer_not_to_say'
                expect(student_survey.parental_status).to eq 'prefer_not_to_say'
                expect(student_survey.single_parent).to eq 'prefer_not_to_say'
                expect(student_survey.socio_economic_status).to eq 'prefer_not_to_say'
              end
            end

            context 'if the submission belongs to a location with hidden demographics' do
              let(:location) { create :location, country: country }

              before do
                # Being a bit sneaky here.
                country.update(hidden_demographics: hidden_demographics)
                StudentSurvey.last.submission.update(location: location)

                # Refresh
                visit current_path
              end

              it 'lets you submit & marks answers as prefer not to say' do
                click_button 'Confirm and submit assessment'
                expect(page).to have_content "Thank you,\nyou did it!"

                student_survey = StudentSurvey.last
                expect(student_survey.sex).to eq 'prefer_not_to_say'
                expect(student_survey.ethnic_group).to eq 'prefer_not_to_say'
                expect(student_survey.identifies_disability_as).to eq 'prefer_not_to_say'
                expect(student_survey.religion).to eq 'prefer_not_to_say'
                expect(student_survey.age_group).to eq 'prefer_not_to_say'
                expect(student_survey.parental_status).to eq 'prefer_not_to_say'
                expect(student_survey.single_parent).to eq 'prefer_not_to_say'
                expect(student_survey.socio_economic_status).to eq 'prefer_not_to_say'
              end
            end
          end
        end
      end
    end
  end

  context 'as a multi academy trust' do
    let(:organisation) { create :organisation, :multi_academy_trust, :with_student_surveys_enabled }

    context 'with staff surveys processed' do
      let(:assessment) { create :assessment, :employee_assessment_processed, organisation: organisation }
      let(:location) { create :location, :with_representative, assessment: assessment }
      let!(:rep) { location.representative }

      context 'and student surveys launched' do
        let(:owner) { assessment.organisation.owner }

        before do
          sign_in_and_otp owner
          visit root_path
          expect(page).to have_content('Launch Student Survey')
          click_link 'Launch Survey'
          expect(page).to have_content('You have launched your Student Surveys')
          expect(page).not_to have_content('Share this link with your students')
          sign_out owner
        end

        it 'only representatives can see a link to share with their students' do
          rep.update(confirmed_at: Time.now)
          sign_in_and_otp rep
          visit root_path
          expect(page).to have_content('Share this link with your students')
        end

        it 'students can see a welcome page' do
          visit "/organisations/#{organisation.id}/student_surveys/start?location_id=#{location.id}"

          expect(page).to have_content('Welcome!')
          expect(page).to have_content('Congratulations! You have been invited to answer the GEC Student Survey')
        end

        context 'when filling out student survey' do
          let(:section) { FactoryBot.create(:section, :student, :with_questions, number: 1) }
          let!(:section_2) { FactoryBot.create(:section, :student, :with_questions, number: 2, survey: section.survey) }

          context 'students see the correct questions' do
            before do
              assessment.student_survey = section.survey
              visit "/organisations/#{organisation.id}/student_surveys/start?location_id=#{location.id}"
              click_link "Let's go!"
            end

            it 'it works' do
              expect(page).to have_content section.questions.first.title
              expect(page).to have_content section.lead
              expect(page).to_not have_content section_2.lead
            end

            context 'when a question has some help text' do
              let(:help_text) { FFaker::Lorem.phrase }

              before do
                section.questions.first.update(help: help_text)
                visit "/organisations/#{organisation.id}/student_surveys/start?location_id=#{location.id}"
                click_link "Let's go!"
              end

              it 'can view the help text' do
                expect(page).to have_content section.questions.first.title
                find("#test-help-#{section.questions.first.id}").click
                expect(page).to have_content help_text
              end

              context 'using the navigation to go to a different section' do
                context 'when not all questions are answered for the current section' do
                  before do
                    expect(page).to have_content section.lead
                    click_button 'Continue'
                  end

                  it 'they are prompted to complete all the questions first' do
                    # required questions have red asterisks
                    expect(page).to have_content "#{section.questions.first.title} *"
                    expect(page).to have_content 'Please complete all the questions'
                  end

                  context 'using navigation to go to a different section' do
                    before do
                      click_link '2'
                    end

                    it 'works' do
                      expect(page).to have_content section_2.lead
                    end

                    context 'if the user completes the final section' do
                      before do
                        complete_student_survey_section(section_2)
                        click_button 'Continue'
                      end

                      it 'takes them back to the first incomplete section' do
                        expect(page).to have_content section.lead
                      end
                    end
                  end
                end
              end

              context 'when all questions are answered for the current section' do
                before do
                  expect(page).to have_content section.lead
                  complete_student_survey_section(section)
                  click_button 'Continue'
                end

                it 'they are taken to the next section' do
                  expect(page).to have_content section_2.lead
                end
              end
            end
          end
        end
      end
    end
  end
end
