require 'rails_helper'

RSpec.describe 'Launching the employee self-assessment', type: :feature do

  context 'as an organisation owner' do
    let(:user) { FactoryBot.create :user, :confirmed }
    let!(:section) { FactoryBot.create :section, :representative, :with_questions }
    let!(:self_assessment) {FactoryBot.create(:self_assessment, user: user)}

    before do
      sign_in user
    end

    context 'before completing my self assessment' do
      it 'I cannot launch an assessment' do
        visit root_path
        expect(page).to have_button('Launch Assessment', disabled: true)
      end
    end

    context 'after completing my self assessment' do
      before do
        self_assessment.update(submitted_at: Time.now)
      end

      it 'I can launch an assessment' do
        visit root_path
        click_button 'Launch Assessment'
        expect(page).to have_content "You have launched your employee assessments"
      end
    end
  end

end