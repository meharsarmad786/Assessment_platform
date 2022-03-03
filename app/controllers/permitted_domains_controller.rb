class PermittedDomainsController < ApplicationController
  before_action :authenticate_user!
  before_action :find_organisation_and_assessment

  def index; end

  def update_all
    if @organisation.update(organisation_params)
      redirect_to after_update_path, notice: 'Permitted domains saved'
    else
      render :index
    end
  end

  private

  def organisation_params
    params.require(:organisation).permit(:permitted_domains)
  end

  def find_organisation_and_assessment
    @organisation = current_user.owner_of
    redirect_to root_path, alert: 'You need to be the owner of an organisation to do that' and return unless @organisation

    @assessment = @organisation.current_assessment
  end

  def after_update_path
    if @assessment.in_state? :setting_up
      assessment_path(@assessment)
    else
      edit_user_registration_path
    end
  end
end
