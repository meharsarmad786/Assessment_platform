class Organisations::PermittedDomainsController < ApplicationController
  before_action :authenticate_user!
  before_action :find_organisation_and_assessment, :redirect_unless_owner!
  before_action :ensure_assessment_is_paid!


  def edit; end

  def update
    if @organisation.update(organisation_params)
      redirect_to after_update_path, notice: 'Permitted domains saved'
    else
      render :edit
    end
  end

  private

  def organisation_params
    params.require(:organisation).permit(:permitted_domains)
  end

  def find_organisation_and_assessment
    @organisation = Organisation.find(params[:organisation_id])
    @assessment = @organisation.current_assessment
  end

  def redirect_unless_owner!
    if @organisation.owner != current_user
      flash[:alert] = 'You do not have permission to do that'
      redirect_to root_path and return
    end
  end

  def after_update_path
    if @organisation.current_assessment.in_state? :setting_up
      assessment_path(@assessment)
    else
      edit_user_registration_path(@organisation.owner)
    end
  end
end
