require 'rails_helper'

RSpec.describe 'Viewing GEC mark', type: :feature do
  let!(:section) { FactoryBot.create(:section, :representative_survey, :with_questions, number: 1)}
  let!(:section_2) { FactoryBot.create(:section, :representative_survey, :with_questions, number: 2)}
  let(:user) { FactoryBot.create :user, :confirmed }
  let(:organisation) { FactoryBot.create :organisation, :complete_with_info, owner: user }
  let!(:assessment) { FactoryBot.create :assessment, :paid }

  context 'as an organisation owner' do
    before do
      assessment.update(organisation: organisation)
      sign_in user
    end

    context 'before completing the self-assessment' do
      before do
        visit '/'
      end
      it 'the dashboard shows the placeholder mark widget' do
        expect(page).to have_content('Your GEC mark will appear here')
        expect(page).to_not have_content('You can now display your GEC membership Mark for 2020')
      end
    end

    context 'after completing the self-assessment' do
      before do
        assessment.transition_to! :self_assessment_launched
        assessment.transition_to! :self_assessment_closed
        visit '/'
      end

      it 'the dashboard shows the Membership widget' do
        expect(page).to_not have_content('Your GEC mark will appear here')
        expect(page).to have_content('You can now display your GEC membership Mark for 2020')
      end

      it 'the user can visit the Mark information page and download assets' do
        click_link 'Your mark explained'
        expect(page).to have_content('You have been granted a lifetime license to display your mark')
        click_link 'Download Assets'
      end
    end

    context 'after launching the employee assessment' do
      before do
        assessment.transition_to! :self_assessment_launched
        assessment.transition_to! :self_assessment_closed
        assessment.transition_to! :employee_assessment_launched
        visit '/'
      end

      it 'the dashboard shows the Membership widget' do
        expect(page).to_not have_content('Your GEC mark will appear here')
        expect(page).to have_content('You can now display your GEC membership Mark for 2020')
      end

      it 'the user can visit the Mark information page and download assets' do
        click_link 'Your mark explained'
        expect(page).to have_content('You have been granted a lifetime license to display your mark')
        click_link 'Download Assets'
      end
    end

    context 'after closing the employee assessment' do
      before do
        assessment.transition_to! :self_assessment_launched
        assessment.transition_to! :self_assessment_closed
        assessment.transition_to! :employee_assessment_launched
      end

      context 'with only positive answers' do
        let!(:answer) { create(:answer, :likert) }
        before do
          answer.submission.update!(assessment: assessment, submitted_at: Time.now)
          answer.answer_value.update!(chosen_option: :agree)
          visit '/'
          Sidekiq::Testing.inline! { click_link 'Close Assessment' }
        end
  
        it 'the dashboard shows the GEC DISTINCTION widget' do
          expect(page).to_not have_content('You can now display your GEC membership Mark for 2020')
          expect(page).to have_content('You have been awarded a DISTINCTION for 2020')
        end

        it 'the user can visit the Mark information page and download assets' do
          click_link 'Your mark explained'
          expect(page).to have_content('You have been granted a lifetime license to display your mark')
          within("#default-mark-test") do
           expect(page).to have_link 'Download Assets'
          end
          within("#distinction-mark-test") { click_link 'Download Assets' }
        end
      end

      context 'with only a mark of 75%' do
        let!(:answer) { create(:answer, :likert) }
        let!(:answer2) { create(:answer, :likert) }
        let!(:answer3) { create(:answer, :likert) }
        let!(:answer4) { create(:answer, :likert) }

        before do
          [answer, answer2, answer3].each do |ans|
            ans.submission.update!(assessment: assessment, submitted_at: Time.now)
            ans.answer_value.update!(chosen_option: :agree)
          end
          answer4.submission.update!(assessment: assessment, submitted_at: Time.now)
          answer4.answer_value.update!(chosen_option: :disagree)
          visit '/'
          Sidekiq::Testing.inline! { click_link 'Close Assessment' }
        end
  
        it 'the dashboard shows the GEC MERIT widget' do
          expect(page).to_not have_content('You can now display your GEC membership Mark for 2020')
          expect(page).to have_content('You have been awarded a MERIT for 2020')
        end

        it 'the user can visit the Mark information page and download assets' do
          click_link 'Your mark explained'
          expect(page).to have_content('You have been granted a lifetime license to display your mark')
          within("#default-mark-test") do
            expect(page).to have_link 'Download Assets'
          end
          within("#merit-mark-test") { click_link 'Download Assets' }
        end
      end

      context 'with only a mark of 67%' do
        let!(:answer) { create(:answer, :likert) }
        let!(:answer2) { create(:answer, :likert) }
        let!(:answer3) { create(:answer, :likert) }

        before do
          [answer, answer2].each do |ans|
            ans.submission.update!(assessment: assessment, submitted_at: Time.now)
            ans.answer_value.update!(chosen_option: :agree)
          end
          answer3.submission.update!(assessment: assessment, submitted_at: Time.now)
          answer3.answer_value.update!(chosen_option: :disagree)
          visit '/'
          Sidekiq::Testing.inline! { click_link 'Close Assessment' }
        end
  
        it 'the dashboard shows the GEC PASS widget' do
          expect(page).to_not have_content('You can now display your GEC membership Mark for 2020')
          expect(page).to have_content('You have been awarded a PASS for 2020')
        end

        it 'the user can visit the Mark information page and download assets' do
          click_link 'Your mark explained'
          expect(page).to have_content('You have been granted a lifetime license to display your mark')
          within("#default-mark-test") do
            expect(page).to have_link 'Download Assets'
          end
          within("#pass-mark-test") { click_link 'Download Assets' }
        end
      end

      context 'with only a mark of 50%' do
        let!(:answer) { create(:answer, :likert) }
        let!(:answer2) { create(:answer, :likert) }

        before do
          answer.submission.update!(assessment: assessment, submitted_at: Time.now)
          answer.answer_value.update!(chosen_option: :agree)
          answer2.submission.update!(assessment: assessment, submitted_at: Time.now)
          answer2.answer_value.update!(chosen_option: :disagree)
          visit '/'
          Sidekiq::Testing.inline! { click_link 'Close Assessment' }
        end
  
        it 'the dashboard shows the Membership widget' do
          expect(page).to have_content('You can now display your GEC membership Mark for 2020')
        end

        it 'the user can visit the Mark information page and download assets' do
          click_link 'Your mark explained'
          expect(page).to have_content('You have been granted a lifetime license to display your mark')
          click_link 'Download Assets'
        end
      end
    end
  end
end