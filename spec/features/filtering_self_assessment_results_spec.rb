require 'rails_helper'

RSpec.describe 'Filtering self assessment results', type: :feature do
  let!(:answer) { create(:answer, :progress) }
  let(:user) { answer.submission.result.user }
  let!(:assessment) { answer.submission.assessment }
  let(:organisation) { create :organisation, :complete_with_info }
  let(:question) { answer.question }
  let!(:locations) { FactoryBot.create_list :location, 2, assessment: assessment }

  before do
    # Give the user a name so we can spot them in the results
    user.update(name: FFaker::Name.name)

    assessment.update(organisation: organisation)
    # Make sure assessment is for the survey that has been answered
    assessment.representative_survey = answer.question.section.survey
    # The user must be the organisation owner.
    organisation.update!(owner: user)
    assessment.transition_to! :setting_up
    assessment.transition_to! :self_assessment_launched
    answer.submission.update(submitted_at: Time.now)
    assessment.transition_to! :self_assessment_closed
    answer.answer_value.update!(chosen_option: :yes)
    sign_in user
    visit '/'
  end

  it 'does not work without representatives' do
    click_link 'View full results'
    expect(page).to_not have_button 'Filter results'
  end

  context 'with representatives' do
    let!(:rep) { create :user, name: FFaker::Name.name }
    let!(:answer_2) { create(:answer, :progress, question: answer.question) }

    before do
      # Set the two reps
      locations.first.update(representative: user)
      locations.second.update(representative: rep)
      answer.submission.update(location: locations.first)
      answer_2.submission.update(location: locations.second, submitted_at: Time.now, assessment: assessment)
      answer_2.answer_value.update!(chosen_option: :yes)

      visit '/'
      click_link 'View full results'
    end

    it 'can filter results', js: true do
      expect(page).to have_content 'Filter Results'
      expect(page).to_not have_link 'Clear filters'

      section_score = find(:css, ".text-green-score")

      # Check we have both answers visible first
      expect(section_score).to have_text('2')

      # Apply a filter.
      click_button 'Filter results'
      click_button 'Location'
      check locations.first.name
      within ('.modal') do
        click_button 'Filter results'
      end
      expect(section_score).to have_text('1')

      # And clear the filters.
      click_link 'Clear filters'
      expect(section_score).to have_text('2')
    end

    it 'shows the responses of the reps', js: true do
      expect(page).to have_content 'Filter Results'
      click_button "Expand section #{question.section.number} question scores"
      find('.js-test-reveal-question-details').click
      location_row = find(".js-answer-yes")
      expect(location_row).to have_text locations.second.representative.name
      expect(location_row).to have_text locations.second.name
    end

    it 'can filter away representatives responses', js: true do
      expect(page).to have_content 'Filter Results'
      expect(page).to_not have_link 'Clear filters'

      click_button "Expand section #{question.section.number} question scores"
      find('.js-test-reveal-question-details').click

      # Check both responses are there
      expect(page).to have_text locations.first.representative.name
      expect(page).to have_text locations.second.representative.name

      # Apply a filter.
      click_button 'Filter results'
      click_button 'Location'
      check locations.second.name
      within ('.modal') do
        click_button 'Filter results'
      end

      click_button "Expand section #{question.section.number} question scores"
      find('.js-test-reveal-question-details').click

      # Need the page to reload
      expect(page).to_not have_css('.modal')

      expect(page).to_not have_text locations.first.representative.name
      expect(page).to have_text locations.second.representative.name

      # And clear the filters.
      click_link 'Clear filters'

      # This sleep is needed because the page already has this stuff on it
      # so Capybara tries to interact before the page reloads
      sleep 2
      click_button "Expand section #{question.section.number} question scores"
      find('.js-test-reveal-question-details').click

      expect(page).to have_text locations.first.representative.name
      expect(page).to have_text locations.second.representative.name
    end

    context 'with an important question' do
      before do
        answer.question.update!(important: true)
        answer.answer_value.update!(chosen_option: :no)
      end

      it 'has a tooltip showing the location that gave a bad answer', js: true do
        visit '/'
        click_link 'View full results'
        find('.expand-button').click
        within "#test-question-#{answer.question.id}" do
          location = locations.first.name
          expect(page).to_not have_text(location)
          find("[data-target='tooltip.trigger']").click
          expect(page).to have_text(location)
        end
      end

    end
  end
end
