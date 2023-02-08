require 'rails_helper'

RSpec.describe 'When managing recommendations', type: :feature do
  let(:admin) { create :admin, :previously_signed_in }
  let(:question) { create :question, :likert }
  let(:student_question) { create :question, :student_likert }
  before { admin_sign_in_and_otp admin }

  describe 'creating new recommendation', js: true do
    it 'can create new recommendation for a staff question' do
      visit new_admins_question_recommendation_path(question)
      fill_in 'recommendation_title', with: 'Recommendation title'
      find('trix-editor#recommendation_body').click.set('Recommendation body')
      select 'Education', from: 'recommendation_category'
      click_button 'Save'
      expect(page).to have_content 'Recommendation was successfully created.'
    end

    it 'can create new recommendation for a student question' do
      visit new_admins_question_recommendation_path(student_question)
      fill_in 'recommendation_title', with: 'Recommendation title'
      find('trix-editor#recommendation_body').click.set('Recommendation body')
      select 'Education', from: 'recommendation_category'
      click_button 'Save'
      expect(page).to have_content 'Recommendation was successfully created.'
    end

    context 'if a recommendation already exists' do
      let!(:recommendation) { create :recommendation, question: question }

      it 'errors if the position has been taken' do
        visit new_admins_question_recommendation_path(question)
        fill_in 'recommendation_title', with: 'Recommendation title'
        find('trix-editor#recommendation_body').click.set('Recommendation body')
        select 'Education', from: 'recommendation_category'
        fill_in 'recommendation_position', with: recommendation.position
        click_button 'Save'
        expect(page).to have_content 'Position has already been taken'
      end
    end
  end

  describe 'updating a recommendation' do
    let!(:recommendation) { create :recommendation, question: question }
    let(:new_title) { FFaker::Lorem.sentence }
    let(:new_body) { FFaker::Lorem.paragraph }

    it 'can update a recommendation', js: true do
      visit admins_question_recommendations_path(question)
      click_link 'Edit'
      fill_in 'recommendation_title', with: new_title
      find('trix-editor#recommendation_body').click.set(new_body)

      click_button 'Save'
      expect(page).to have_content 'Recommendation was successfully updated.'
      expect(page).to have_content new_title
      expect(page).to have_content new_body
      expect(page).to_not have_content recommendation.title
      expect(page).to_not have_content recommendation.body
    end

    it 'errors if the updated position has been taken' do
      visit edit_admins_question_recommendation_path(question, recommendation)
      fill_in 'recommendation_title', with: ''
      click_button 'Save'
      expect(page).to have_content "Title can't be blank"
    end
  end

  describe 'deleting a recommendation' do
    let!(:recommendation) { create :recommendation, question: question }

    it 'can delete a recommendation' do
      visit admins_question_recommendations_path(question)
      expect(page).to have_content recommendation.title
      expect(page).to have_content recommendation.body.to_plain_text
      click_link 'Delete'
      expect(page).to have_content 'Recommendation deleted'
      expect(page).to_not have_content recommendation.title
      expect(page).to_not have_content recommendation.body
    end
  end
end
