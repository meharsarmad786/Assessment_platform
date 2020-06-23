require 'rails_helper'

RSpec.describe 'Viewing results', type: :feature do

  it 'works' do
    visit '/results'
    expect(page).to have_content 'Your representatives are finished'
    expect(page).to have_content 'Take a detailed look at your employer results'
  end

end
