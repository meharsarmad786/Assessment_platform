require 'rails_helper'

RSpec.describe EmployeeAssessmentsController do
  let(:employee) { FactoryBot.create :employee }

  it "returns an error if there are no employee survey sections" do
    sign_in_employee employee
    get :new
    expect(flash[:alert]).to include("you cannot complete an assessment at this time")
  end

end
