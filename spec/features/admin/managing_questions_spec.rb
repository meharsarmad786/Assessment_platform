require 'rails_helper'

RSpec.describe 'When managing questions', type: :feature do
  let(:admin) { create :admin, :previously_signed_in }
  before { admin_sign_in_and_otp admin }

  describe 'for self assessments' do
    let!(:section) { create :section, :business_representative }
    let(:survey) { section.survey }

    it 'can create, update and delete progress questions' do
      visit admins_survey_path(survey)
      click_link I18n.t('admins.surveys.show.new_progress_question')

      title = 'A new question title'
      help = 'Some help text'

      # Miss out the title
      fill_in 'question_title', with: ' '
      fill_in 'question_help', with: help

      # this field should be present on progress questions
      page.assert_selector(:id, 'question_important')
      check 'question_important'

      click_button 'commit'
      expect(page).to have_text("Title can't be blank")
      fill_in 'question_title', with: title
      click_button 'commit'

      expect(page).to have_text I18n.t('admins.questions.progress_questions.create.created')
      expect(page).to have_text title

      # Edit
      title = 'A different question title'
      within '.test-question' do
        click_link 'Edit'
      end

      fill_in 'question_title', with: title
      click_button 'commit'
      expect(page).to have_text I18n.t('admins.questions.progress_questions.update.updated')
      expect(page).to have_text title

      # Delete

      within '.test-question' do
        click_link 'Delete'
      end
      # If this becomes a JS test, you'll need to confirm the alert here.
      expect(page).to have_text I18n.t('admins.questions.destroy.deleted')
      expect(page).to_not have_text title
    end

    it 'can create, update and delete tickbox questions' do
      visit admins_survey_path(survey)
      click_link I18n.t('admins.surveys.show.new_tick_question')

      title = 'A new question title'
      help = 'Some help text'
      options = ['Option 1', 'Option 2']

      # Miss out the options
      fill_in 'question_title', with: title
      fill_in 'question_help', with: help

      click_button 'commit'
      expect(page).to have_text("Options can't be blank")
      fill_in 'question_options_as_string', with: options.join("\n")
      click_button 'commit'

      # This field should not show on tickbox questions
      page.assert_no_selector(:id, 'question_important')

      expect(page).to have_text I18n.t('admins.questions.tick_questions.create.created')
      expect(page).to have_text title
      expect(page).to have_text '2 options'

      # Edit
      options.push 'Option 3'
      within '.test-question' do
        click_link 'Edit'
      end

      fill_in 'question_options_as_string', with: options.join("\n")
      click_button 'commit'
      expect(page).to have_text I18n.t('admins.questions.progress_questions.update.updated')
      expect(page).to have_text '3 options'

      # Delete

      within '.test-question' do
        click_link 'Delete'
      end
      # If this becomes a JS test, you'll need to confirm the alert here.
      expect(page).to have_text I18n.t('admins.questions.destroy.deleted')
      expect(page).to_not have_text title
    end
  end

  describe 'for employee assessments', js: true do
    let!(:section) { create :section, :business_employee }
    let(:survey) { section.survey }

    it 'can create, update and delete likert questions' do
      visit admins_survey_path(survey)
      click_link I18n.t('admins.surveys.show.new_likert_question')

      title = 'A new question title'
      help = 'Some help text'
      why_important = 'Some explanation for the important question'

      # Miss out the options
      fill_in 'question_title', with: title
      fill_in 'question_help', with: help

      # this field should be present on likert
      page.assert_selector(:id, 'question_important')
      check 'question_important'

      find('trix-editor#question_why_important').click.set(why_important)

      click_button 'commit'

      expect(page).to have_text I18n.t('admins.questions.likert_questions.create.created')
      expect(page).to have_text title

      # Edit
      within '.test-question' do
        click_link 'Edit'
      end

      expect(page).to have_text(why_important)
      check 'question_reverse_score'
      click_button 'commit'
      expect(page).to have_text I18n.t('admins.questions.likert_questions.update.updated')
      expect(page).to have_text 'Reverse score'

      # Delete

      within '.test-question' do
        click_link 'Delete'
        page.accept_alert
      end

      expect(page).to have_text I18n.t('admins.questions.destroy.deleted')
      expect(page).to_not have_text title
    end

    it 'can manage child questions', js: true do
      visit admins_survey_path(survey)
      click_link I18n.t('admins.surveys.show.new_likert_question')

      title = 'A new question title'
      help = 'Some help text'

      # Miss out the options
      fill_in 'question_title', with: title
      fill_in 'question_help', with: help

      # this field should be present on likert
      page.assert_selector(:id, 'question_important')
      check 'question_important'

      click_button 'commit'

      # Test Likert question creation

      click_link 'New child question'
      click_link 'Likert'

      title = 'A new child question title'
      fill_in 'question_title', with: title
      click_button 'commit'

      expect(page).to have_text I18n.t('admins.questions.likert_questions.create.created')
      expect(page).to have_text(title)
      expect(page).to have_text("#{section.number}.1.1")

      # Test they're always optional
      question_id = Question.find_by!(title: title).id
      within("#test-question-#{question_id}") do
        expect(page).to_not have_text('Required')
      end

      # Test tickbox question creation
      click_link 'New child question'
      click_link 'Tickbox'

      title = 'A new tickbox child question title'
      fill_in 'question_title', with: title
      fill_in 'question_options_as_string', with: "Some\nOptions"
      click_button 'commit'

      expect(page).to have_text I18n.t('admins.questions.tick_questions.create.created')
      expect(page).to have_text(title)
      expect(page).to have_text("#{section.number}.1.2")
    end
  end
end
