require 'rails_helper'

RSpec.describe 'Viewing staff results', type: :feature, js: true do
  # Create an answer to a self-assessment so we can progress the assessment
  # through all the stages.
  # TODO: revert back once business code is removed
  let!(:answer) { create :answer, :progress2 }
  # The assessment we'll be tying stuff to
  let(:assessment) { answer.submission.assessment }
  # We'll move the assessment so it's owned by this org
  let(:organisation) { create :organisation, :school, :complete_with_info2 }
  let(:user) { organisation.owner }

  # Add some locations for filtering later.
  let!(:location_1) { create :location, :with_representative, name: 'London', assessment: assessment }
  let!(:location_2) { create :location, name: 'Glasgow', assessment: assessment }
  # Get the rep for the locations.
  let!(:rep) do
    rep = location_1.representative
    rep.update!(confirmed_at: Time.now)
    location_2.update!(representative: rep)
    rep
  end

  let!(:likert_answer_1) { create :answer, :likert }
  let!(:likert_answer_2) { create :answer, :likert, question: likert_answer_1.question }

  let!(:tick_answer_1) { create :answer, :tick }
  let!(:tick_answer_2) { create :answer, :tick, question: tick_answer_1.question }

  let!(:comment_1) { "Comments for #{location_1.name}" }
  let!(:comment_2) { "Comments for #{location_2.name}" }

  before do
    # The user must be the organisation owner for that assessment.
    assessment.update!(organisation: organisation)
    # The assessment is in the staff assessment state
    assessment.transition_to! :setting_up
    assessment.transition_to! :self_assessment_launched
    answer.submission.update!(submitted_at: Time.now)
    assessment.transition_to! :self_assessment_closed
    assessment.transition_to! :employee_assessment_launched

    assessment.employee_survey = likert_answer_1.question.section.survey
    tick_answer_1.question.section.update!(survey: likert_answer_1.question.section.survey)
    tick_answer_2.question.section.update!(survey: likert_answer_1.question.section.survey)
    likert_answer_2.question.update!(number: likert_answer_1.question.number)
    likert_answer_2.question.section.update!(number: likert_answer_1.question.section.number)

    # Set the answer values
    likert_answer_1.answer_value.update!(chosen_option: :strongly_agree)
    likert_answer_1.submission.update!(
      assessment: assessment,
      location_id: location_1.id,
      submitted_at: Time.now
    )
    tick_answer_1.update!(submission: likert_answer_1.submission)

    likert_answer_2.answer_value.update!(chosen_option: :strongly_disagree)

    # Mark the tick_answers and selected for `tick_answer_2`.
    options_hash = tick_answer_2.answer_value.options
    new_answer_values = options_hash.each_with_object({}) { |(k, _), h| h[k] = 1 }
    tick_answer_2.answer_value.update!(options: new_answer_values)
    likert_answer_2.submission.update!(
      assessment: assessment,
      location_id: location_2.id,
      submitted_at: Time.now
    )
    tick_answer_2.update!(submission: likert_answer_2.submission)

    likert_answer_1.update!(comment: comment_1)
    likert_answer_2.update!(comment: comment_2)

    # add demographic data to reponses
    demographic_data_1 = {
      gender: :woman,
      ethnic_group: :white_british,
      sexuality: :heterosexual,
    }
    likert_answer_1.submission.result.update(demographic_data_1)
    tick_answer_1.submission.result.update(demographic_data_1)
    demographic_data_2 = {
      gender: :man,
      ethnic_group: :white_irish,
      sexuality: :lgbq,
    }
    likert_answer_2.submission.result.update(demographic_data_2)
    tick_answer_2.submission.result.update(demographic_data_2)

    sign_in_and_otp user
    visit '/'
    close_assessment!
    sign_out user
    visit '/'
  end

  context 'Mixpanel tracks ' do
    before do
      sign_in_and_otp rep.reload
      visit '/'
    end

    it 'tracks a view results event with Mixpanel' do
      expect do
        click_link(title: 'View full employee results')
        expect(page).to have_content 'Your staff are finished.'
      end.to change {
        $tracker_log.length
      }.by 4
    end

    it 'sends Mixpanel right data' do
      click_link(title: 'View full employee results')
      expect(page).to have_content 'Your staff are finished.'

      # Check the event and its properties are correct
      parsed_event_message = parse_mixpanel_message(:event)
      expect(parsed_event_message['data']['event']).to eq('View results')
      parsed_event_message_details = parsed_event_message['data']['properties']
      expect(parsed_event_message_details.dig('distinct_id')).to eq("user-#{rep.id}")
      expect(parsed_event_message_details.dig('User role')).to eq('Representative')
      expect(parsed_event_message_details.dig('$email')).to eq(rep.email)
      expect(parsed_event_message_details.dig('Results type')).to eq('Employee assessment')
      expect(parsed_event_message_details.dig('Organisation name')).to eq(user.organisation.name)
      expect(parsed_event_message_details.dig('Organisation type')).to eq(user.organisation.organisation_type.capitalize)

      # Check whether profile properties are right
      # 1. Check first time results were viewed - (set_once)
      parsed_profile_message = parse_mixpanel_message(:profile_update, '$set_once')
      expect(parsed_profile_message['data']['$set_once'].dig('First results viewed').to_date).to eq(Date.current)

      # 2. Check number of times the results were viewed - (increment)
      parsed_profile_message = parse_mixpanel_message(:profile_update, '$add')
      expect(parsed_profile_message['data']['$add'].dig('Number of results viewed')).to eq(1)

      # 3. Check the rest of people properties - (set)
      parsed_profile_message = parse_mixpanel_message(:profile_update, '"$set"')
      parsed_profile_message_details = parsed_profile_message['data']['$set']
      expect(parsed_profile_message_details.dig('$email')).to eq(rep.email)
      expect(parsed_profile_message_details.dig('Last results viewed').to_date).to eq(Date.current)
      expect(parsed_profile_message_details.dig('User role')).to eq('Representative')
    end
  end

  context 'as a rep' do
    before do
      sign_in_and_otp rep.reload
      visit '/'
      click_link(title: 'View full employee results')
    end

    it 'only shows one locations results' do
      resize_to 1920, 1200 do
        expect(page).to have_content location_1.name

        within "#bar-section-#{likert_answer_2.question.section.id}" do
          # This text is what you expect when you have 1 strongly agree response.
          expect(page).to have_css('.test-colour-bar', visible: :hidden, text: '100-100-0-0')
        end

        # Check that the likert question results match as well
        find("#expand-section-#{likert_answer_2.question.section.number}-question-scores").click
        # Wait for it to load
        expect(page).to_not have_text 'Fetching results'
        within "#test-question-#{likert_answer_2.question.id}" do
          expect(page).to have_css('.test-colour-bar', visible: :hidden, text: '100-100-0-0')
        end

        # Check that the results per demographic match too
        find("#expand-#{likert_answer_2.question.id}").click
        # Wait for it to load
        expect(page).to_not have_text 'Loading...'

        # Expect the demographic results to scoped to location
        within "#test-question-#{likert_answer_2.question.id}-demodata" do
          expect(page).to have_css('.test-colour-bar', visible: :hidden, text: '100-100-0-0')
        end

        # Comments are scoped to location
        find('.text-center', text: 'Staff comments (1)').click
        expect(page).to have_content(comment_1)
        expect(page).to_not have_content(comment_2)

        # Close the lickert section
        find("#expand-section-#{likert_answer_2.question.section.number}-question-scores").click

        # Check that the question results match as well
        find("#expand-section-#{tick_answer_2.question.section.number}-question-scores").click
        # # Wait for it to load
        expect(page).to_not have_text 'Fetching results'
        find("#test-question-#{tick_answer_2.question.id}").click
        within "#test-question-#{tick_answer_2.question.id}-option-0" do
          expect(page).to have_css('span', text: '0')
        end

        click_button location_1.name
        expect(page).not_to have_content 'Overall'
        click_link location_2.name

        within "#bar-section-#{likert_answer_2.question.section.id}" do
          # This text is what you expect when you have 1 strongly disagree response.
          expect(page).to have_css('.test-colour-bar', visible: :hidden, text: '100-100-100-100')
        end

        # Check that the expanded results match too
        find("#expand-section-#{likert_answer_2.question.section.number}-question-scores").click
        # Wait for it to load
        expect(page).to_not have_text 'Fetching results'
        within "#test-question-#{likert_answer_2.question.id}" do
          expect(page).to have_css('.test-colour-bar', visible: :hidden, text: '100-100-100-100')
        end

        # Check that the results per demographic match too
        find("#expand-#{likert_answer_2.question.id}").click
        # Wait for it to load
        expect(page).to_not have_text 'Loading...'

        # Expect the demographic results to scoped to location
        within "#test-question-#{likert_answer_2.question.id}-demodata" do
          expect(page).to have_css('.test-colour-bar', visible: :hidden, text: '100-100-100-100')
        end

        # Comments are scoped to location
        find('.text-center', text: 'Staff comments (1)').click
        expect(page).to have_content(comment_2)
        expect(page).to_not have_content(comment_1)

        # Close the lickert section
        find("#expand-section-#{likert_answer_2.question.section.number}-question-scores").click

        # Check that the question results match as well
        find("#expand-section-#{tick_answer_2.question.section.number}-question-scores").click
        # Wait for it to load
        expect(page).to_not have_text 'Fetching results'
        find("#test-question-#{tick_answer_2.question.id}").click
        within "#test-question-#{tick_answer_2.question.id}-option-0" do
          expect(page).to have_css('span', text: '100')
        end
      end
    end

    it 'filtered results are scoped to the correct location' do
      resize_to 1920, 1200 do
        # Open the section
        find("#expand-section-#{likert_answer_2.question.section.number}-question-scores").click
        # Wait for it to load
        expect(page).to_not have_text 'Fetching results'

        # Open the questions
        find("#expand-#{likert_answer_2.question.id}").click
        # Wait for it to load
        expect(page).to_not have_text 'Loading...'

        # Expect the demographic results to scoped to location
        within "#test-question-#{likert_answer_2.question.id}-demodata" do
          # Check the gender filter
          find('label', text: 'Gender').click
          expect(page).to have_content('Woman')
          expect(page).to have_css('.test-colour-bar', visible: :hidden, text: '100-100-0-0')
          expect(page).not_to have_content('Men')

          # Check the sex filter
          find('label', text: 'Race / Ethnicity').click
          expect(page).to have_content('White British')
          expect(page).to have_css('.test-colour-bar', visible: :hidden, text: '100-100-0-0')
          expect(page).not_to have_content('White Irish')

          # Check the sex filter
          find('label', text: 'Orientation').click
          expect(page).to have_content('Heterosexual')
          expect(page).to have_css('.test-colour-bar', visible: :hidden, text: '100-100-0-0')
          expect(page).not_to have_content('LGBQ+')
        end

        # Close the lickert section
        find("#expand-section-#{likert_answer_2.question.section.number}-question-scores").click

        # Change location
        click_button location_1.name
        click_link location_2.name
        expect(page).to_not have_text location_1.name

        # Open the section
        find("#expand-section-#{likert_answer_2.question.section.number}-question-scores").click
        # Wait for it to load
        expect(page).to_not have_text 'Fetching results'

        # Open the questions
        find("#expand-#{likert_answer_2.question.id}").click
        # Wait for it to load
        expect(page).to_not have_text 'Loading...'

        # Expect the demographic results to scoped to location
        within "#test-question-#{likert_answer_2.question.id}-demodata" do
          # Check the gender filter
          find('label', text: 'Gender').click
          expect(page).to have_content('Men')
          expect(page).to have_css('.test-colour-bar', visible: :hidden, text: '100-100-100-100')
          expect(page).not_to have_content('Woman')

          # Check the sex filter
          find('label', text: 'Race / Ethnicity').click
          expect(page).to have_content('White Irish')
          expect(page).to have_css('.test-colour-bar', visible: :hidden, text: '100-100-100-100')
          expect(page).not_to have_content('White British')

          # Check the sex filter
          find('label', text: 'Orientation').click
          expect(page).to have_content('LGBQ+')
          expect(page).to have_css('.test-colour-bar', visible: :hidden, text: '100-100-100-100')
          expect(page).not_to have_content('Heterosexual')
        end
      end
    end
  end
end
