require 'rails_helper'

RSpec.describe MembershipsController do

  context 'as a school' do
    let(:org_type) { "school" }
    context "if the submitted number of employees submitted is not a number" do
      let(:params) { { num_of_respondents: "Not a number", organisation_type: org_type } }
      it 'shows an helpful flash message' do
        patch :create, params: params
        expect(flash[:alert]).to include("The number of staff must be a whole number.")
      end

      it 'shows redirect to the new_membership_path' do
        patch :create, params: params
        expect(response).to redirect_to(new_membership_path)
      end
    end

    context "if the submitted number of employees submitted is not positive number" do
      let(:params) { { num_of_respondents: 0, organisation_type: org_type } }
      it 'shows an helpful flash message' do
        patch :create, params: params
        expect(flash[:alert]).to include('The number of staff must be 1 or greater')
      end

      it 'shows redirect to the new_membership_path' do
        patch :create, params: params
        expect(response).to redirect_to(new_membership_path)
      end
    end
  end

  context 'as a business' do
    let(:org_type) { "business" }
    context "if the submitted number of employees submitted is not a number" do
      let(:params) { { num_of_respondents: "Not a number", organisation_type: org_type } }
      it 'shows an helpful flash message' do
        patch :create, params: params
        expect(flash[:alert]).to include("The number of employees must be a whole number.")
      end

      it 'shows redirect to the new_membership_path' do
        patch :create, params: params
        expect(response).to redirect_to(new_membership_path)
      end
    end

    context "if the submitted number of employees submitted is not positive number" do
      let(:params) { { num_of_respondents: 0, organisation_type: org_type } }
      it 'shows an helpful flash message' do
        patch :create, params: params
        expect(flash[:alert]).to include('The number of employees must be 1 or greater')
      end

      it 'shows redirect to the new_membership_path' do
        patch :create, params: params
        expect(response).to redirect_to(new_membership_path)
      end
    end
  end
end
