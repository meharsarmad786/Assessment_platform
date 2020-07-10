require 'rails_helper'

RSpec.describe 'Viewing the resource hub' do
  let(:resource_title) { "How to Recruit for Equality and Retain Female Talent" }
  before do
    visit '/resources'
  end

  it 'works' do
    expect(page).to have_content 'eLearning Hub'
    expect(page).to have_link resource_title
  end

  it 'can view a single resource' do
    click_link resource_title
    expect(page).to have_content resource_title
    expect(page).to have_content '1'
    expect(page).to have_content 'Assess and Address Your Biases'
  end
end
