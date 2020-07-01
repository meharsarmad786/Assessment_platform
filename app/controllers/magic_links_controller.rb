# Directs behaviour for creating a magic link which employees can use to
# complete their assessment.
class MagicLinksController < ApplicationController
  before_action :find_organisation!

  def new; end

  def create
    # Check the domain matches
    @email = params[:email]
    parsed_email = Mail::Address.new(email)
    domain = parsed_email.domain

    unless domain == @organisation.domain
      flash.now[:alert] = 'Sorry, your email address does not match the organisation owner'
      render :new
      return
    end

  end

  private

  def find_organisation!
    @organisation = Organisation.find params[:organisation_id]
  end
end
