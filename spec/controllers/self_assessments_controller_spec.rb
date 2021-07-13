require 'rails_helper'

RSpec.describe SelfAssessmentsController do
  let(:user) { FactoryBot.create :user, :confirmed }
  let!(:section) { FactoryBot.create :section, :business_representative }
  let!(:assessment) { FactoryBot.create :assessment, :self_assessment_launched }

  describe 'POST create' do
    before do
      sign_in user
    end

    context 'if the user is not authorised' do
      it 'redirects to the dashboard and shows an error' do
        post :create, params: {assessment_id: assessment.id}
        expect(flash.alert).to include 'You do not have permission to do that'
      end
    end

    context 'if the self-assessment failed to create' do
      before do
        assessment.organisation.update(owner: user)
        allow_any_instance_of(SelfAssessment).to receive(:valid?).and_return(false)
      end

      it 'redirects to the dashboard and shows an error' do
        post :create, params: {assessment_id: assessment.id}
        expect(flash.alert).to include 'Oops, something went wrong! Please try again'
      end
    end

  end
end
