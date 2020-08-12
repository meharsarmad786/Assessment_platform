require 'rails_helper'

RSpec.describe 'Viewing the resource hub' do
  let(:business_resource_title) { "How to Recruit for Equality and Retain Female Talent" }
  # TODO: this test will break once we add real education resources...
  let(:education_resource_title) { "TEST Dashboard - Education resource" }

  it "doesn't work if you're not signed in" do
    visit '/resources'
    expect(page).to have_content "You need to sign in or sign up before continuing"
  end

  context 'signed in as an organisation owner' do
    let!(:organisation) { create :organisation }

    before do
      sign_in organisation.owner
      visit '/resources'
    end

    context 'for a school' do
      before do
        organisation.update!(organisation_type: :school)
        visit '/resources'
      end

      it 'works' do
        expect(page).to have_content 'eLearning Hub'
        expect(page).to have_link education_resource_title
      end

      it 'can view a single resource' do
        click_link education_resource_title
        expect(page).to have_content education_resource_title
        expect(page).to have_content 'This is the intro copy for the education resource'
      end
    end

    context 'for a business' do
      it 'works' do
        expect(page).to have_content 'eLearning Hub'
        expect(page).to have_link business_resource_title
      end

      it 'can view a single resource' do
        click_link business_resource_title
        expect(page).to have_content business_resource_title
        expect(page).to have_content '1'
        expect(page).to have_content 'Assess and Address Your Biases'
      end
    end
  end

  context 'signed in as a rep' do
    let!(:location) { create :location, :with_representative }
    let!(:assessment) { create :assessment, organisation: location.organisation }

    before do
      location.representative.update!(confirmed_at: Time.now)
      sign_in location.representative
    end

    it 'does not work' do
      visit '/resources'
      expect(page).to have_content "You must be signed in as an organisation owner"
    end
  end
end
