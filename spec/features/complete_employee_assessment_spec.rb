require 'rails_helper'

RSpec.describe 'Completing the Employee Assessment' do
  let!(:section) { FactoryBot.create :section, survey: :employee }
  let!(:submission) { FactoryBot.create :submission, :employee }

  context 'with a new employee' do
    let(:email) { FFaker::Internet.email }
    let(:assessment) { create(:assessment) }
    let(:organisation) { assessment.organisation }
    let!(:section) { FactoryBot.create(:section, :employee, :with_questions, number: 1)}
    let!(:section_2) { FactoryBot.create(:section, :employee, :with_questions, number: 2)}
 
    before do
      # Make a token. One day I'd like this test to cover the magic link
      # journey but I'm just trying to fix the existing tests for now. We'll
      # need to be able to read emails from tests and stuff and that's gonna
      # take time, and it's 4:30pm on a Friday.
      #
      # At least I've simulated the arrival.
      token = MagicLink.for(email, organisation)
      visit employees_sign_in_path(token: token)
      click_link "Let's do this!"
    end
    
    context "if the user doesn't complete the form" do
      scenario 'the user is prompted to complete the form' do
        click_button 'Continue'
        expect(page).to have_content 'Please complete all the questions'
      end
    end

    context "if the user partially completes the form" do
      scenario 'the user is prompted to complete the form' do
        expect(page).to have_content section.questions.first.title
        page.choose("answers_#{section.questions.first.id}_agree")
        click_button 'Continue'
        expect(page).to have_content section.questions.first.title
        expect(page).to have_content 'Please complete all the questions'
      end
    end

    context 'if the user completes the form' do
      scenario 'they are taken to the next section' do
        page.choose("answers_#{section.questions.first.id}_agree")
        page.choose("answers_#{section.questions.second.id}_agree")
        page.choose("answers_#{section.questions.third.id}_agree")
        page.choose("answers_#{section.questions.fourth.id}_agree")
        page.choose("answers_#{section.questions.fifth.id}_agree")
        click_button 'Continue'
        expect(page).to have_content(section_2.title)
        expect(page).to have_content(section_2.questions.first.title)
      end
    end

    # TODO: What about when they complete it? (not this story).
  end
end
