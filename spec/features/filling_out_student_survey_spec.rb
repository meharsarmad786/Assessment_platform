require 'rails_helper'

RSpec.describe 'Filling out student survey', js: true, type: :feature do
  context 'state school with student surveys enabled' do
    context 'as a state school' do
      let(:organisation) { create :organisation, :with_student_surveys_enabled }
      context 'with staff surveys processed' do
        let(:assessment) { create :assessment, :employee_assessment_processed, organisation: organisation }

        context 'and student surveys launched' do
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
end
