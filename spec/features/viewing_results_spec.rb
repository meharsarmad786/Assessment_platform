require 'rails_helper'

RSpec.describe 'Viewing results', type: :feature do

  context 'with some results in the DB' do
    before do
      FactoryBot.create_list :section, 3, :with_answered_questions, :representative
    end

    context 'if the user is signed in' do
      let(:user) { Section.first.answers.first.submission.assessment.user }

      before do
        # The user has to be confirmed in order to see anything at all.
        user.update(confirmed_at: Time.now)
        sign_in user
      end

      context 'without a completed submission' do
        it 'cannot see an overview of the results on the dashboard' do
          expect(page).to have_content 'Your results will appear here'
          expect(page).to_not have_content 'Here are your Self-Assessment results'
        end

        it 'does not show any results' do
          visit '/results'
          expect(page).to_not have_content 'Your representatives are finished'
        end
      end

      context 'if the user has completed their submission' do
        before do
          user.self_assessments.first.submission.update(submitted_at: Time.now)
          visit '/'
        end

        it 'can see an overview of the results on the dashboard' do
          expect(page).not_to have_content 'Your results will appear here'
          expect(page).to have_content 'Here are your Self-Assessment results'
        end

        it 'shows the full results on the results page' do
          visit '/results'
          expect(page).to have_content 'Your representatives are finished'
          expect(page).to have_content 'Take a detailed look at your employer results'
          # Pick a random question
          test_question = Question.order('RANDOM()').first
          expect(page).to have_text(test_question.title)

          # Get one of the scores
          answer_count = test_question.
            answers.
            where(answer_value: 'yes').
            size

          # Find the score area for this question
          question_area = page.find(
            :css,
            "#test-question-#{test_question.id} .test-scores"
          )

          # And look for that score.
          within(question_area) do
            section_score = find(:css, ".border-green-score")
            expect(section_score).to have_text(answer_count)
          end
        end
      end
    end

    context 'if the user is not signed in' do
      it 'does not show any results' do
        visit '/results'
        expect(page).to_not have_content 'Your representatives are finished'
      end
    end
  end
end
