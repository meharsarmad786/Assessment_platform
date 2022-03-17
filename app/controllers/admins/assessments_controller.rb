class Admins::AssessmentsController < Admins::BaseController
  before_action :set_assessment
  # Allows an admin to push an assessment through the payment step
  def skip_payment
    if @assessment.paid?
      redirect_to admins_users_path, alert: 'This assessment has already been paid for.'
    else
      @assessment.transition_to! :setting_up

      if @assessment.organisation.school_type == 'multi_academy_trust'
        @assessment.organisation.update!(has_locations: true)
      end

      redirect_to admins_users_path, notice: 'Assessment successfully pushed through payment.'
    end
  end

  private

  def set_assessment
    @assessment = Assessment.find(params[:id])
  end
end
