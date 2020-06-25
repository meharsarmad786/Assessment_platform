require 'rails_helper'

RSpec.describe 'Completing the Employee Assessment' do
  let!(:section) { FactoryBot.create :section, survey: :employee }

  it 'can view the assessment page' do
    visit '/employee_assessment'
    expect(page).to have_content 'Employee assessment'
    expect(page).to have_content  section.title
  end
end
