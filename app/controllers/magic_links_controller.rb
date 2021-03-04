# Directs behaviour for creating a magic link which employees can use to
# complete their assessment.
class MagicLinksController < ApplicationController
  before_action :find_organisation!, :ensure_assessment_launched!
  layout 'rainbow'

  def new; end

  def create
    # Check the domain matches
    @email = params[:email]
    parsed_email = Mail::Address.new(@email)
    domain = parsed_email.domain

    unless @organisation.permitted_domains_array.include? domain
      flash.now[:alert] = 'You need an organisational email address in order to complete this assessment'
      render :new, status: 422
      return
    end

    # Send them an email, show a confirmation page
    # TODO: Send in background
    EmployeeMailer.magic_link(@email, @organisation.id).deliver_now

    render :check_your_email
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
