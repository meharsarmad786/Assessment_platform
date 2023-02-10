require 'rails_helper'

RSpec.describe 'Viewing student results', type: :feature do
  let!(:answer) { create(:answer, :student_likert) }
  let!(:answer2) { create(:answer, :student_likert) }
  let!(:survey) { answer.question.section.survey }
  let!(:assessment) { answer.submission.assessment }
  let(:organisation) { assessment.organisation }
  let(:owner) { organisation.owner }

  before do
    assessment.organisation.enable_student_surveys!
    assessment.update!(student_survey: survey)
    answer2.question.section.update(survey: survey)

    assessment.transition_to! :setting_up
    assessment.transition_to! :self_assessment_launched
    assessment.transition_to! :self_assessment_closed
    assessment.transition_to! :employee_assessment_launched
    assessment.transition_to! :employee_assessment_closed
    assessment.transition_to! :employee_assessment_processed

    assessment.launch_student_survey!
    assessment.reload
  end

  context 'before the students have submitted their responses' do
    before do
      sign_in_and_otp owner
      visit '/'
    end

    it 'trying to view the results redirects with a nice flash message' do
      visit "/assessments/#{assessment.id}/survey_results/student"
      expect(page).to have_content 'You cannot view the survey results, there are no responses yet.'
      expect(page).to have_content 'You have launched your Student Surveys'
    end
  end

  context 'if the students have submitted their responses' do
    before do
      # The employees have submitted their responses
      answer.submission.update!(assessment: assessment, submitted_at: Time.now)
      answer2.submission.update!(assessment: assessment, submitted_at: Time.now)

      sign_in_and_otp owner
      visit '/'
    end

    it 'shows the Close survey widget' do
      expect(page).to have_content 'Close Survey'
    end

    it 'shows the engagement thermometer' do
      expect(page).to have_content 'Your Student Surveys have been live for'
      expect(page).to have_content 'Your completion rate is'
    end

  #   it 'the results page has the section and question titles', js: true do
  #     Sidekiq::Testing.inline! do
  #       click_link 'Close Survey'
  #     end

  #     expect(page).to have_content 'Here are your Student results'
  #     click_link 'View full student results'
  #     find("#expand-section-#{answer.question.section.number}-question-scores").click
  #     find("#expand-section-#{answer2.question.section.number}-question-scores").click

  #     # Give the page more height; the second section might be off screen
  #     resize_to 1_920, 1_200 do
  #       expect(page).to have_content answer.question.title
  #       expect(page).to have_content answer.question.section.title
  #       expect(page).to have_content answer2.question.title
  #       expect(page).to have_content answer2.question.section.title
  #     end
  #   end

  #   context 'if something goes wrong when closing the assessment' do
  #     before do
  #       allow_any_instance_of(Assessment)
  #         .to receive(:update!)
  #         .and_raise
  #     end

  #     it 'the user is redirected to the dashboard with an error message' do
  #       Sidekiq::Testing.inline! do
  #         click_link 'Close Survey'
  #         expect(page).to have_content 'Oops, something went wrong. Please try again.'
  #       end
  #       expect(page).to have_content 'Close Survey'
  #     end
  #   end

  #   context 'closing the assessment and then visiting the dashboard' do
  #     before do
  #       Sidekiq::Testing.inline! do
  #         click_link 'Close Survey'
  #       end
  #     end

  #     it 'the dashboard shows the student results summary widget' do
  #       expect(page).to have_content 'Here are your Student results'
  #       expect(page).to have_content 'Your Student Survey results are ready to view.'
  #     end

  #     it 'the dashboard colour bars match the results page', js: true do
  #       def find_colour_ratios(preview = false)
  #         element_id = "##{"preview-" if preview}bar-section-#{answer.question.section.id}"
  #         expect(page).to have_css("#{element_id} .test-colour-bar", visible: false)
  #         page.find(element_id).find('.test-colour-bar', visible: false).text
  #       end

  #       # Visit the Results page
  #       visit "/assessments/#{assessment.id}/survey_results/student"
  #       colour_ratios_on_results_page = find_colour_ratios

  #       # Visit the dashboard
  #       visit '/'
  #       colour_ratios_on_dashboard = find_colour_ratios(true)

  #       expect(colour_ratios_on_dashboard).to eq colour_ratios_on_results_page
  #     end
  #   end

  #   context 'with a recommended resource for a question' do
  #     let(:section_number) { answer.question.section.number }

  #     before do
  #       Sidekiq::Testing.inline! do
  #         click_link 'Close Survey'
  #       end
  #       # answer.submission.assessment.organisation.update(
  #       #   educational_setting_type: EducationalSettingType.names.sample,
  #       #   website: FFaker::Internet.http_url,
  #       #   cluster_chain_or_mat: 'no',
  #       #   student_body_makeup: :mixed_sex
  #       # )
  #     end

  #     context 'if the organisation is a school', js: true do
  #       let(:resource_title) { 'TEST Dashboard - Education resource' }
  #       let(:resource_id) { '6402216' }
  #       let(:why_important) { 'This is some text to explain why this is important' }

  #       before do
  #         answer.question.update(resource_one: resource_id)
  #         answer.question.update(why_important: why_important)
  #         answer.question.update(resource_one: resource_id)
  #         visit "/assessments/#{assessment.id}/survey_results/student"
  #       end

  #       it 'can view recommended resources for a question' do
  #         resize_to 1920, 1200 do
  #           find("#expand-section-#{section_number}-question-scores").click
  #           el = find("#expand-#{answer.question.id}")
  #           page.scroll_to(el, :center)
  #           el.click
  #           expect(page).to have_content resource_title
  #         end
  #       end

  #       it 'can view Why this is important text block' do
  #         resize_to 1920, 1200 do
  #           find("#expand-section-#{section_number}-question-scores").click
  #           el = find("#expand-#{answer.question.id}")
  #           page.scroll_to(el, :center)
  #           el.click
  #           expect(page).to have_content why_important
  #         end
  #       end
  #     end
  #   end

  #   context 'with a recommendations for a question' do
  #     let(:section_number) { answer.question.section.number }
  #     let!(:recommendation_1) { create :recommendation, question: answer.question, position: 1 }
  #     let!(:recommendation_2) { create :recommendation, question: answer.question, position: 2 }
  #     let!(:recommendation_3) { create :recommendation, question: answer.question, position: 3 }
  #     let!(:recommendation_4) { create :recommendation, question: answer.question, position: 4 }

  #     before do
  #       close_assessment!
  #     end

  #     context 'for a question without resources' do
  #       before do
  #         visit "/assessments/#{assessment.id}/survey_results/student"
  #         expect(page).to have_content 'Your students are finished'
  #         find("#expand-section-#{section_number}-question-scores").click
  #         el = find("#expand-#{answer.question.id}")
  #         page.scroll_to(el, :center)
  #         el.click
  #       end

  #       it 'can view the recommended for a question', js: true do
  #         expect(page).to have_content recommendation_1.title
  #         expect(page).to have_content recommendation_1.body.to_plain_text
  #       end

  #       it 'only displays the top three recommendations', js: true do
  #         expect(page).to have_content recommendation_1.title
  #         expect(page).to have_content recommendation_2.title
  #         expect(page).to have_content recommendation_3.title
  #         expect(page).not_to have_content recommendation_4.title
  #       end

  #       it 'displays the recommendations in postion order', js: true do
  #         expect(page) =~ /#{recommendation_1.title}.*#{recommendation_2.title}.*#{recommendation_4.title}/
  #       end
  #     end

  #     context 'for a question with resources' do
  #       # These live in our test Dato project.
  #       let(:resource_title) { 'TEST Dashboard - Education resource' }
  #       let(:resource_id) { '6402214' }

  #       before do
  #         answer.question.update(resource_one: resource_id)
  #         visit "/assessments/#{assessment.id}/survey_results/student"
  #       end

  #       it 'can only view the recommendations not the resources', js: true do
  #         expect(page).to have_content 'Your students are finished'
  #         find("#expand-section-#{section_number}-question-scores").click
  #         el = find("#expand-#{answer.question.id}")
  #         page.scroll_to(el, :center)
  #         el.click
  #         expect(page).to have_content recommendation_1.title
  #         expect(page).not_to have_content resource_title
  #       end
  #     end
  #   end

  #   context 'for a child question', js: true do
  #     context 'with no answers' do
  #       # Make a new question but don't answer it.
  #       let!(:question) do
  #         create :question, :likert, section: answer.question.section, parent_question: answer.question
  #       end
  #       let(:section_number) { question.section.number }

  #       it 'does not show the question', js: true do
  #         close_assessment!
  #         visit "/assessments/#{assessment.id}/survey_results/student"
  #         find("#expand-section-#{section_number}-question-scores").click
  #         # Wait for it to load
  #         expect(page).to have_text answer.question.title
  #         expect(page).to_not have_text question.title
  #       end
  #     end

  #     context 'with some answers' do
  #       let!(:original_minimum_granularity) { Rails.configuration.minimum_granularity }
  #       let(:section_number) { answer.question.section.number }

  #       before do
  #         # Make a new answer for a new question
  #         @answer = create :answer, :likert
  #         @answer.submission.update!(assessment: assessment, submitted_at: Time.now)
  #         # Mark that question as a child of another question that already exists
  #         @answer.question.update!(
  #           parent_question: answer.question,
  #           section: answer.question.section
  #         )
  #         Rails.configuration.minimum_granularity = 1
  #       end

  #       after do
  #         Rails.configuration.minimum_granularity = original_minimum_granularity
  #       end

  #       context 'if there are not enough answers' do
  #         it 'does not show the question' do
  #           close_assessment!
  #           visit "/assessments/#{assessment.id}/survey_results/student"
  #           find("#expand-section-#{section_number}-question-scores").click
  #           # Wait for it to load
  #           expect(page).to have_text answer.question.title
  #           expect(page).to_not have_text @answer.question.title
  #         end
  #       end

  #       context 'if there are enough answers' do
  #         before do
  #           @answer2 = create :answer, :likert, question: @answer.question
  #           @answer2.submission.update!(assessment: assessment, submitted_at: Time.now)
  #         end

  #         it 'does show the question' do
  #           close_assessment!
  #           visit "/assessments/#{assessment.id}/survey_results/student"
  #           find("#expand-section-#{section_number}-question-scores").click
  #           # Wait for it to load
  #           expect(page).to have_text answer.question.title
  #           expect(page).to have_text @answer.question.title
  #         end
  #       end
  #     end
  #   end

  #   context 'for an important question' do
  #     before do
  #       answer.question.update! important: true
  #     end

  #     context 'if we have a minimum threshold hiding demographic results, but overall score was bad' do
  #       let!(:original_minimum_granularity) { Rails.configuration.minimum_granularity }
  #       before do
  #         answer.answer_value.update! chosen_option: 0
  #         answer2.answer_value.update! chosen_option: 0

  #         Rails.configuration.minimum_granularity = 6
  #         close_assessment!
  #         visit "/assessments/#{assessment.id}/survey_results/student"
  #       end

  #       after do
  #         Rails.configuration.minimum_granularity = original_minimum_granularity
  #       end

  #       it 'shows a flag', js: true do
  #         within '.test-flag' do
  #           expect(page).to have_css('svg')
  #           expect(page).to have_text(1)
  #         end
  #         # Expand the section
  #         find("#expand-section-#{answer.question.section.number}-question-scores").click
  #         # Check for the flag & tooltip
  #         within "#test-question-#{answer.question.id}" do
  #           expect(page).to_not have_text(I18n.t('assessments.survey_results.flag.important_tooltip'))
  #           find("[data-target='tooltip.trigger']").click
  #           expect(page).to have_text(I18n.t('assessments.survey_results.flag.important_tooltip'))
  #         end
  #       end
  #     end

  #     context 'if the answer was bad' do
  #       context 'for a reverse_score: false question' do
  #         before do
  #           answer.answer_value.update!(chosen_option: 0)
  #           close_assessment!
  #           visit "/assessments/#{assessment.id}/survey_results/student"
  #         end

  #         it 'shows a flag for the section, with a number' do
  #           within '.test-flag' do
  #             expect(page).to have_css('svg')
  #             expect(page).to have_text(1)
  #           end
  #         end

  #         it 'shows a flag next to the question, which shows a tooltip', js: true do
  #           # Expand the section
  #           find("#expand-section-#{answer.question.section.number}-question-scores").click
  #           # Check for the flag & tooltip
  #           within "#test-question-#{answer.question.id}" do
  #             expect(page).to_not have_text(I18n.t('assessments.survey_results.flag.important_tooltip'))
  #             find("[data-target='tooltip.trigger']").click
  #             expect(page).to have_text(I18n.t('assessments.survey_results.flag.important_tooltip'))
  #           end
  #         end
  #       end

  #       context 'for a reverse_score: true question' do
  #         before do
  #           answer.question.update reverse_score: true
  #           answer.answer_value.update!(chosen_option: 4)
  #           close_assessment!
  #           visit "/assessments/#{assessment.id}/survey_results/student"
  #         end

  #         it 'shows a flag for the section, with a number' do
  #           within '.test-flag' do
  #             expect(page).to have_css('svg')
  #             expect(page).to have_text(1)
  #           end
  #         end

  #         it 'shows a flag next to the question, which shows a tooltip', js: true do
  #           # Expand the section
  #           find("#expand-section-#{answer.question.section.number}-question-scores").click
  #           # Check for the flag & tooltip
  #           within "#test-question-#{answer.question.id}" do
  #             expect(page).to_not have_text(I18n.t('assessments.survey_results.flag.important_tooltip'))
  #             find("[data-target='tooltip.trigger']").click
  #             expect(page).to have_text(I18n.t('assessments.survey_results.flag.important_tooltip'))
  #           end
  #         end
  #       end
  #     end

  #     context 'if the answer was good' do
  #       context 'for a reverse_score: false question' do
  #         before do
  #           answer.answer_value.update!(chosen_option: 4)
  #           close_assessment!
  #           visit "/assessments/#{assessment.id}/survey_results/student"
  #         end

  #         it 'does not show a flag' do
  #           expect(page).to_not have_css('.test-flag')
  #         end
  #       end

  #       context 'for a reverse_score: true question' do
  #         before do
  #           answer.question.update reverse_score: true
  #           answer.answer_value.update!(chosen_option: 0)
  #           close_assessment!
  #           visit "/assessments/#{assessment.id}/survey_results/student"
  #         end

  #         it 'does not show a flag' do
  #           expect(page).to_not have_css('.test-flag')
  #         end
  #       end
  #     end
    end

  #   context 'with two similar employees' do
  #     before do
  #       demographic_data = {
  #         gender: :woman,
  #         sex: :woman,
  #         ethnic_group: :white_british,
  #         sexuality: :heterosexual,
  #         religion: :christian,
  #         parental_status: :parent,
  #         disability: :no,
  #         belief_in_equal_opportunities: :yes
  #       }
  #       answer.submission.result.update(demographic_data)
  #       answer2.submission.result.update(demographic_data)
  #       close_assessment!
  #       visit "/assessments/#{assessment.id}/survey_results/student"
  #     end
  #   end
  # end

  # context 'with two dissimilar employees' do
  #   let!(:answer3) { create(:answer, :likert) }
  #   let!(:answer4) { create(:answer, :likert, question: answer3.question) }

  #   before do
  #     assessment.employee_survey = answer3.question.section.survey

  #     # Pair the self assessment answers with the employee answers.
  #     # (Representative questions have corresponding employee assessment questions)
  #     answer3.question.update!(number: answer.question.number)
  #     answer3.question.section.update!(number: answer.question.section.number)
  #     answer4.question.update!(number: answer2.question.number)
  #     answer4.question.section.update!(number: answer2.question.section.number)

  #     # Set the answer values
  #     answer3.answer_value.update!(chosen_option: :strongly_agree)
  #     answer4.answer_value.update!(chosen_option: :strongly_disagree)
  #     answer3.submission.update!(
  #       assessment: assessment,
  #       submitted_at: Time.now
  #     )
  #     answer4.submission.update!(
  #       assessment: assessment,
  #       submitted_at: Time.now
  #     )
  #     # Set the employee genders
  #     answer3.submission.result.update!({
  #       gender: :woman,
  #       sex: :woman,
  #       ethnic_group: :asian_chinese,
  #       sexuality: :lgbq,
  #       religion: :muslim,
  #       parental_status: :carer,
  #       disability: :yes,
  #       belief_in_equal_opportunities: :no
  #     })
  #     answer4.submission.result.update!({
  #       gender: :man,
  #       sex: :man,
  #       ethnic_group: :white_british,
  #       sexuality: :heterosexual,
  #       religion: :christian,
  #       parental_status: :parent,
  #       disability: :no,
  #       belief_in_equal_opportunities: :yes
  #     })

  #     sign_in_and_otp owner
  #     visit '/'
  #   end
  # end

  # context 'with a reverse_score likert question' do
  #   context 'with two dissimilar employees' do
  #     let!(:answer3) { create(:answer, :reverse_likert) }
  #     let!(:answer4) { create(:answer, :reverse_likert, question: answer3.question) }
  #     before do
  #       assessment.employee_survey = answer3.question.section.survey

  #       # Pair the self assessment answers with the employee answers.
  #       # (Representative questions have corresponding employee assessment questions)
  #       answer3.question.update!(number: answer.question.number)
  #       answer3.question.section.update!(number: answer.question.section.number)
  #       answer4.question.update!(number: answer2.question.number)
  #       answer4.question.section.update!(number: answer2.question.section.number)
  #       # Set the answer values
  #       answer3.answer_value.update!(chosen_option: :strongly_disagree)
  #       answer4.answer_value.update!(chosen_option: :strongly_agree)
  #       answer3.submission.update!(
  #         assessment: assessment,
  #         submitted_at: Time.now
  #       )
  #       answer4.submission.update!(
  #         assessment: assessment,
  #         submitted_at: Time.now
  #       )
  #       # Set the employee genders
  #       answer3.submission.result.update!({
  #         gender: :woman,
  #         sex: :woman,
  #         ethnic_group: :asian_chinese,
  #         sexuality: :lgbq,
  #         religion: :muslim,
  #         parental_status: :carer,
  #         disability: :yes,
  #         belief_in_equal_opportunities: :no
  #       })
  #       answer4.submission.result.update!({
  #         gender: :man,
  #         sex: :man,
  #         ethnic_group: :white_british,
  #         sexuality: :heterosexual,
  #         religion: :christian,
  #         parental_status: :parent,
  #         disability: :no,
  #         belief_in_equal_opportunities: :yes
  #       })

  #       sign_in_and_otp owner
  #       visit '/'
  #     end
  #   end

  #   context 'V2 survey with two dissimilar employees' do
  #     let!(:answer3) { create(:answer, :reverse_likert) }
  #     let!(:answer4) { create(:answer, :reverse_likert, question: answer3.question) }
  #     before do
  #       assessment.employee_survey = answer3.question.section.survey
  #       assessment.employee_survey.update!(demographics_version: 'v2')

  #       # Pair the self assessment answers with the employee answers.
  #       # (Representative questions have corresponding employee assessment questions)
  #       answer3.question.update!(number: answer.question.number)
  #       answer3.question.section.update!(number: answer.question.section.number)
  #       answer4.question.update!(number: answer2.question.number)
  #       answer4.question.section.update!(number: answer2.question.section.number)
  #       # Set the answer values
  #       answer3.answer_value.update!(chosen_option: :strongly_disagree)
  #       answer4.answer_value.update!(chosen_option: :strongly_agree)
  #       answer3.submission.update!(
  #         assessment: assessment,
  #         submitted_at: Time.now
  #       )
  #       answer4.submission.update!(
  #         assessment: assessment,
  #         submitted_at: Time.now
  #       )
  #       answer3.submission.result.update!({
  #         socio_economic_status: :never_lower,
  #         pregnancy: :yes
  #       })
  #       answer4.submission.result.update!({
  #         socio_economic_status: :currently_lower,
  #         pregnancy: :no
  #       })

  #       sign_in_and_otp owner
  #       visit '/'
  #     end
  #   end
  # end

  # context 'with two dissimilar self assessment submissions' do
  #   let!(:answer3) { create(:answer, :progress, question: answer.question) }

  #   before do
  #     answer3.question.update!(section_id: answer.question.section.id)
  #     answer.submission.update!(
  #       assessment: assessment,
  #       submitted_at: Time.now
  #     )
  #     answer3.submission.update!(
  #       assessment: assessment,
  #       submitted_at: Time.now
  #     )
  #   end

  #   context 'and two dissimilar employees' do
  #     let!(:answer3) { create(:answer, :likert) }

  #     before do
  #       assessment.employee_survey = answer3.question.section.survey

  #       # Pair the self assessment answers with the employee answers.
  #       # (Representative questions have corresponding employee assessment questions)
  #       answer3.question.update!(number: answer.question.number)
  #       answer3.question.section.update!(number: answer.question.section.number)

  #       # Set the answer values
  #       answer3.answer_value.update!(chosen_option: :strongly_agree)
  #       answer3.submission.update!(
  #         assessment: assessment,
  #         submitted_at: Time.now
  #       )

  #       sign_in_and_otp owner
  #       visit '/'
  #       close_assessment!
  #     end
  #   end
  # end

  # context 'with 7 employees' do
  #   let!(:answer_1) { create(:answer, :likert) }
  #   let!(:answer_2) { create(:answer, :likert) }
  #   let!(:answer_3) { create(:answer, :likert) }
  #   let!(:answer_4) { create(:answer, :likert) }
  #   let!(:answer_5) { create(:answer, :likert) }
  #   let!(:answer_6) { create(:answer, :likert) }
  #   let!(:answer_7) { create(:answer, :likert) }
  #   let!(:answers) { [answer_1, answer_2, answer_3] }
  #   let!(:answers) { [answer_4, answer_5, answer_6, answer_7] }
  #   let!(:question) { answer_1.question }
  #   let!(:original_minimum_granularity) { Rails.configuration.minimum_granularity }

  #   before do
  #     assessment.employee_survey = question.section.survey
  #     # It's a V2 survey
  #     assessment.employee_survey.update! demographics_version: 'v2'
  #     answers.each do |answer|
  #       # Set the answer values
  #       answer.answer_value.update!(chosen_option: :strongly_agree)
  #       answer.submission.update!(
  #         assessment: assessment,
  #         submitted_at: Time.now
  #       )

  #       # Join all the answers up to the same question
  #       answer.update!(question: question)

  #       # Set the employee demographics
  #       # (These are v2 demographics)
  #       answer.submission.result.update!({
  #         sex: :woman,
  #         gender: :matches_assignment_at_birth,
  #         ethnic_group: :asian_or_asian_british,
  #         sexuality: :lgbq,
  #         religion: :christian,
  #         parental_status: :parent,
  #         disability: :no,
  #         age: :'30_39',
  #         socio_economic_status: :never_lower
  #       })
  #     end

  #     answers.each do |answer|
  #       # Set the answer values
  #       answer.answer_value.update!(chosen_option: :strongly_disagree)
  #       answer.submission.update!(
  #         assessment: assessment,
  #         submitted_at: Time.now
  #       )

  #       # Join all the answers up to the same question
  #       answer.update!(question: question)

  #       # Set the employee demographics
  #       # (as above, are v2)
  #       answer.submission.result.update!({
  #         sex: :man,
  #         gender: :matches_assignment_at_birth,
  #         ethnic_group: :asian_or_asian_british,
  #         sexuality: :heterosexual,
  #         religion: :christian,
  #         parental_status: :parent,
  #         disability: :no,
  #         age: :'30_39',
  #         socio_economic_status: :never_lower
  #       })
  #     end
  #     sign_in_and_otp owner
  #     visit '/'
  #     close_assessment!
  #     click_link 'View full employee results'
  #   end

  #   after do
  #     Rails.configuration.minimum_granularity = original_minimum_granularity
  #   end

  #   it 'should display top 3 and bottom 3 demographics for a question', js: true do
  #     resize_to 1920, 4000 do
  #       find("#expand-section-#{question.section.number}-question-scores").click
  #       find("#expand-#{question.id}").click

  #       expect(page).to have_text('Demographic breakdown')
  #       expect(page).to have_text('Groups who responded most negatively:')
  #       expect(page).to have_text('Groups who responded most positively:')
  #       # I've also picked a group, here, to try and cover that too.
  #       expect(page).to have_css('.test-top-3-label', text: 'Parents, guardians and carers')
  #       expect(page).to have_css('.test-top-3-label', text: 'Women')

  #       expect(page).to have_css('.test-bottom-3-label', text: 'Men')
  #     end
  #   end

  #   it 'should display all demographics for a question', js: true do
  #     resize_to 1920, 4000 do
  #       find("#expand-section-#{question.section.number}-question-scores").click
  #       find("#expand-#{question.id}").click

  #       expect(page).to have_text('All demographics')
  #       find('.test-all-demographics-tab-link').click

  #       expect(page).to have_css('.test-all-demographics-label', text: 'Parents, guardians and carers')
  #     end
  #   end

  #   it 'renders all demographics in top 3 / bottom 3 by default', js: true do
  #     resize_to 1920, 4000 do
  #       find("#expand-section-#{question.section.number}-question-scores").click
  #       find("#expand-#{question.id}").click

  #       # Wait for it to load
  #       expect(page).not_to have_text 'Loading...'
  #       # There are multiple on the page hidden, find the one that is not obscured
  #       all = all('.test-filter-all', obscured: false).first

  #       expect(all.checked?).to be true
  #     end
  #   end

  #   it 'can filter by demographic', js: true do
  #     Rails.configuration.minimum_granularity = 6
  #     resize_to 1920, 4000 do
  #       find("#expand-section-#{question.section.number}-question-scores").click
  #       find("#expand-#{question.id}").click

  #       # Wait for it to load
  #       expect(page).not_to have_text 'Loading...'

  #       expect(page).to have_css('.test-bottom-3-label', text: '30 - 39')
  #       # There are multiple on the page hidden, find the one that is not obscured
  #       filter = all('.test-filter-gender', obscured: false).first

  #       filter.click
  #       # page should have transitioned to all demographics as there are less than 6
  #       expect(page).to have_css('.test-all-demographics-label', text: 'Cisgender')

  #       # Click All filter
  #       find('.test-filter-all', obscured: false).click

  #       # Expect to see men again, page should have transitioned back to top 3 bottom 3
  #       expect(page).to have_css('.test-bottom-3-label', text: '30 - 39')
  #     end
  #   end

  #   it 'does not show results below the minimum granularity after filtering by demographics', js: true do
  #     Rails.configuration.minimum_granularity = 4
  #     resize_to 1920, 4000 do
  #       find("#expand-section-#{question.section.number}-question-scores").click
  #       find("#expand-#{question.id}").click

  #       # Wait for it to load
  #       expect(page).not_to have_text 'Loading...'

  #       # There are multiple on the page hidden, find the one that is not obscured
  #       filter = all('.test-filter-sexuality', obscured: false).first
  #       filter.click
  #       # should be 3 happy LGBQ+s and 4 unhappy Heterosexuals! expect LGBQ+ to be hidden
  #       expect(page).not_to have_css('.test-top-3-label', text: 'LGBQ+')
  #       expect(page).to have_css('.test-all-demographics-label', text: 'Heterosexual')
  #     end
  #   end

  #   it 'shows a message if there is no data above the minimum granularity', js: true do
  #     Rails.configuration.minimum_granularity = 6
  #     resize_to 1920, 4000 do
  #       find("#expand-section-#{question.section.number}-question-scores").click
  #       find("#expand-#{question.id}").click

  #       # Wait for it to load
  #       expect(page).not_to have_text 'Loading...'

  #       # There are multiple on the page hidden, find the one that is not obscured
  #       filter = all('.test-filter-sexuality', obscured: false).first
  #       filter.click
  #       # should be 3 happy LGBQ+s and 4 unhappy Heterosexuals! expect LGBQ+ to not be hidden
  #       expect(page).not_to have_css('.test-top-3-label', text: 'LGBQ+')
  #       expect(page).not_to have_css('.test-bottom-3-label', text: 'Heterosexual')
  #       expect(page).to have_text('Demographic groups representing fewer than 6 staff cannot be displayed, as to protect their anonymity.')
  #     end
  #   end
  # end
end
