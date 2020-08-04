require 'rails_helper'

RSpec.describe 'Answering tickbox questions' do
  let!(:submission) { create :submission, :employee }

  context 'as an employee' do
    let(:email) { FFaker::Internet.email }
    let(:assessment) { create(:assessment) }
    let(:organisation) { assessment.organisation }
    let!(:section) { create(:section, :tick, number: 1)}

    it 'saves your answers' do
      token = MagicLink.for(email, organisation)
      visit employees_sign_in_path(token: token)
      click_link "Let's do this!"
      option = section.questions.first.options.first
      check option
      click_button 'Save progress'
      expect(page).to have_checked_field(option)
    end

  end

end