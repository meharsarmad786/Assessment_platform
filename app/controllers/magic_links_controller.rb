# Directs behaviour for creating a magic link which employees can use to
# complete their assessment.
class MagicLinksController < ApplicationController
  include ::MagicLinks::Sending
  before_action :find_organisation!, :ensure_assessment_launched!
  layout 'rainbow'

  def new; end

  def create
    error_message = 'You need an organisational email address in order to complete this assessment'

    send_email(
      mailer_method: :magic_link,
      not_permitted_error: error_message
    )
  end

  private

  def find_organisation!
    @organisation = Organisation.find params[:organisation_id]
  end

  def ensure_assessment_launched!
    unless @organisation.current_assessment.in_state? :employee_assessment_launched
      redirect_to root_path, alert: 'Sorry, that assessment is unavailable'
    end
  end
end
