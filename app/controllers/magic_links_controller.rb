# Directs behaviour for creating a magic link which employees can use to
# complete their assessment.
class MagicLinksController < ApplicationController
  before_action :find_organisation!
  layout 'rainbow'

  def new; end

  def create
    # Check the domain matches
    @email = params[:email]
    parsed_email = Mail::Address.new(@email)
    domain = parsed_email.domain

    unless @organisation.permitted_domains.split(',').include? domain
      flash.now[:alert] = 'You need an organisational email address in order to complete this assessment'
      render :new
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
end
