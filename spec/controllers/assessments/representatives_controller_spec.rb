require 'rails_helper'

RSpec.describe Assessments::RepresentativesController do
  let(:assessment) { FactoryBot.create :assessment, :setting_up }
  let(:user) { assessment.organisation.owner }
  let!(:location) { FactoryBot.create :location, assessment: assessment }

  before do
    user.update!(confirmed_at: Time.now)
    sign_in user
  end

  it 'errors if the user did not choose whether to add reps' do
    post :create, params: {
      assessment_id: assessment.id,
      locations: {}
    }
    expect(flash[:alert]).to include('Please choose whether you would like to add representatives to help fill out your Self Assessment')
  end

  it 'can add a location rep' do
    post :create, params: {
      assessment_id: assessment.id,
      representatives: 'yes',
      locations: {
        "#{location.id}": { name: 'Steve', email: 'steve@example.com' }
      },
    }

    location.reload

    expect(location.temp_representative_name).to eq('Steve')
    expect(location.temp_representative_email).to eq('steve@example.com')
  end

  it 'can add permitted domains to multi_academy_trust' do
    organisation = assessment.organisation
    organisation.update(organisation_type: 'school', school_type: 'multi_academy_trust')

    post :create, params: {
      assessment_id: assessment.id,
      representatives: 'yes',
      locations: {
        "#{location.id}": { name: 'Steve', email: 'steve@example.com' }
      },
    }

    expect(assessment.organisation.reload.permitted_domains).to include('example.com')
  end

  it 'does not duplicate permitted domains' do
    location_2 = FactoryBot.create :location, assessment: assessment
    organisation = assessment.organisation
    organisation.update(permitted_domains: 'original.com', organisation_type: 'school', school_type: 'multi_academy_trust')

    post :create, params: {
      assessment_id: assessment.id,
      representatives: 'yes',
      locations: {
        "#{location.id}": { name: 'Steve', email: 'steve@example.com' },
        "#{location_2.id}": { name: 'Lucy', email: 'lucy@example.com' }
      },
    }

    expect(assessment.organisation.reload.permitted_domains).to eq('original.com,example.com')
  end
end
