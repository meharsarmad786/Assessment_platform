class Admins::AssessmentsController < ApplicationController
  before_action :set_assessment
  # Allows an admin to push an assessment through the payment step
  def skip_payment
    if @assessment.paid?
      redirect_to admins_users_path, alert: 'This assessment has already been paid for.'
    else
      # TODO: skip stripe
      # TODO: handle MATs
      redirect_to admins_users_path, notice: 'Assessment successfully pushed through payment.'
    end
  end

  private

  def set_assessment
    @assessment = Assessment.find(params[:id])
  end
end
