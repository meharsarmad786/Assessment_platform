require 'rails_helper'

RSpec.describe "Editing an organisation's permitted domains", type: :feature do
  let!(:organisation) { FactoryBot.create :organisation, :school }
  let(:assessment) { FactoryBot.create :assessment, :setting_up, organisation: organisation }
  let(:new_domain) { FFaker::Internet.domain_name }

  before do
    sign_in_and_otp assessment.organisation.owner
    visit '/'
    click_link 'Start assessment'
    click_button 'Continue'
  end

  it 'works' do
    expect(page).to have_content(assessment.organisation.permitted_domains)
    click_link 'Edit permitted domains'
    fill_in 'organisation_permitted_domains', with: new_domain
    click_button 'Update'
    expect(page).to have_content 'Permitted domains saved'
    expect(page).to have_content "Let's just check everything is correct"
    expect(page).to have_content "@#{new_domain}"
  end

  context 'not entering any domains' do
    it 'shows an error' do
      click_link 'Edit permitted domains'
      fill_in 'organisation_permitted_domains', with: ''
      click_button 'Update'
      expect(page).to_not have_content 'Permitted domains saved'
      expect(page).to have_content "Permitted domains can't be blank"
    end
  end

  context 'once the assessment has been launched' do
    before do
      click_link 'Confirm'
    end

    it 'works' do
      click_link 'My Account'
      expect(page).to have_content(assessment.organisation.permitted_domains)
      click_link 'Edit permitted domains'
      fill_in 'organisation_permitted_domains', with: new_domain
      click_button 'Update'
      expect(page).to have_content 'Permitted domains saved'
      expect(page).to have_content 'Account settings'
      expect(page).to have_content "@#{new_domain}"
    end
  end
end
