require 'rails_helper'

RSpec.describe 'Viewing results', type: :feature do

  it 'works' do
    visit '/results'
    expect(page).to have_content 'Your representatives are finished'
    expect(page).to have_content 'Take a detailed look at your employer results'
  end

  context 'with some results in the DB' do
    before do
      FactoryBot.create_list :section, 3, :with_answered_questions, :representative
    end

    it 'shows those answers' do
      visit '/results'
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

      # And look for that score. Open to improvement; I'm not sure looking for
      # a number is a particularly strong test. I've tried to narrow the search
      # to a small area to avoid false positives with question numbers etc.
      within(question_area) do
        section_score = find(:css, ".border-green-score")
        expect(section_score).to have_text(answer_count)
      end
    end
  end

end
