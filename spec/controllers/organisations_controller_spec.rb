require 'rails_helper'

RSpec.describe OrganisationsController do
  let(:user) { FactoryBot.create :user, :confirmed }
  let!(:organisation) { FactoryBot.create :organisation }
  let!(:assessment) { FactoryBot.create :assessment, :self_assessment_launched, organisation: organisation }
  let!(:self_assessment) { FactoryBot.create :self_assessment, user: user }
  let(:reason_for_signup) { FFaker::Company.catch_phrase }

  let(:params) { {
    id: organisation.id,
    self_assessment_id: self_assessment.id,
    organisation: {
      reason_for_signup: reason_for_signup
    },
    assessment: {
      gender_pay_gap: 10
    }
  } }

  context 'editing an organisation' do

    context 'as a non-organisation owner' do
      before do
        sign_in user
      end

      it 'does not allow editing' do
        patch :update, params: params
        expect(flash.alert).to include('You do not have permission to do that')
      end
    end

    context 'as the organisation owner' do
      before do
        organisation.update(owner: user)
        sign_in user
      end

      it 'shows an error if not all the fields are present' do
        patch :update, params: params
        expect(flash.alert).to include('Please complete all the fields')
        expect(organisation.reload.reason_for_signup).to eq reason_for_signup
      end
    end
  end

end
