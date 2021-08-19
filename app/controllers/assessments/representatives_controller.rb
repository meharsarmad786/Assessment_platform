# Responsible for adding representatives to an assessment.
class Assessments::RepresentativesController < ApplicationController
  before_action :authenticate_user!
  before_action :find_assessment, :find_organisation, :find_locations, :check_if_representatives_added
  before_action :ensure_assessment_is_paid!

  def new
    if @organisation.organisation_type == 'school'
      render 'new_school'
      return
    else
      render 'new_business'
      return
    end
  end

  def create
    unless params[:representatives].present?
      flash.now[:alert] = "Please choose whether you would like to add representatives to help fill out your Self Assessment"
      if @organisation.organisation_type == 'school'
        render 'new_school'
        return
      else
        render 'new_business'
        return
      end
    end

    # Shortcut to the final check; if any reps were previously added, clear them
    # off.
    if params[:representatives] == 'no'
      @locations.each do |location|
        location.update(temp_representative_name: nil, temp_representative_email: nil)
      end
      redirect_to assessment_path(@assessment) and return
    end

    if params[:representatives] == 'yes'
      params[:locations].each do |id, rep|
        location = @locations.find(id)
        name = rep["name"]
        email = rep["email"]

        # Set the temporary names and emails, we'll create the users once the
        # assessment is launched.
        location.update(temp_representative_name: name, temp_representative_email: email)
      end

      if @locations.reload.all?(&:has_temp_representative?)
        # All is well, go to final check.
        redirect_to assessment_path(@assessment)
      else
        flash.now[:alert] = "Please provide the name and email of one representive for each location"
        if @organisation.organisation_type == 'school'
          render 'new_school'
          return
        else
          render 'new_business'
          return
        end
      end
    end
  end

  private

  def check_if_representatives_added
    @representatives_added = @locations.any? &:has_temp_representative?
  end

  def find_assessment
    @assessment = current_user.owner_of.assessments.find params[:assessment_id]
  end

  def find_organisation
    @organisation = current_user.owner_of
  end

  def find_locations
    @locations = @assessment.locations.includes(:representative)
  end
end
