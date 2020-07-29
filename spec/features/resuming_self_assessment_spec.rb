require 'rails_helper'

RSpec.describe 'Resuming a self assessment' do
  let!(:section) { FactoryBot.create(:section, :representative, :with_questions, number: 1)}
  let!(:section_2) { FactoryBot.create(:section, :representative, :with_questions, number: 2)}
  let!(:assessment) { FactoryBot.create :assessment, :self_assessment_launched }
  let(:user) { FactoryBot.create :user, :confirmed }

  context 'as a rep with a location and a completed section' do
    let!(:locations) { FactoryBot.create_list :location, 5, :with_representative, organisation: assessment.organisation }

    before do
      locations.first.update(representative: user)
    end

    it 'takes me to the next section' do
      sign_in user
      visit '/'
      click_link 'Complete self-assessment'
      complete_self_assessment_section(section)
      click_button 'Next'
      visit '/'
      click_link 'Complete self-assessment'
      expect(page).to have_content section_2.title
    end
  end

  context 'as an owner (e.g. no location)' do
    let(:organisation_name) { FFaker::Company.name }
    let(:industry) { Industry.names.sample }
    let(:gender_pay_gap) { 0 }
    let(:reason_for_signup) { FFaker::Company.catch_phrase }

    before do
      assessment.organisation.update(owner: user)
      sign_in user
      visit '/'
      click_link 'Complete self-assessment'
      fill_in 'organisation[name]', with: organisation_name
      select industry, from: 'organisation_industry'
      fill_in 'assessment[gender_pay_gap]', with: gender_pay_gap
      fill_in 'organisation[reason_for_signup]', with: reason_for_signup
      choose 'assessment_female_led_yes'
      choose 'assessment_equal_leadership_yes'
      choose 'assessment_equal_management_yes'
      click_button 'Next'
    end
    
    context 'with a partially complete section' do
      before do
        page.choose("answers_#{section.questions.first.id}_yes")
        click_button 'Next'
      end

      it 'takes me to that section' do
        visit '/'
        click_link 'Complete self-assessment'
        expect(page).to have_content section.title
      end
    end

    context 'with a fully complete section' do
      before do
        complete_self_assessment_section(section)
        click_button 'Next'
      end

      it 'takes me to the next section' do
        visit '/'
        click_link 'Complete self-assessment'
        expect(page).to have_content(section_2.title)
      end
    end
  end

end
