# Responsible for adding representatives to an assessment.
class Assessments::RepresentativesController < ApplicationController
  before_action :authenticate_user!
  before_action :find_assessment, :find_organisation, :find_locations

  def new
    @representatives_added = @locations.any? &:temp_representative_name
  end

  def create
    unless params[:representatives].present?
      flash.now[:alert] = "Please choose whether you would like to add representatives to help fill out your Self Assessment"
      render :new and return
    end

    # Shortcut to the final check
    if params[:representatives] == 'no'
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

      if @locations.all?(&:temp_representative_name) && @locations.all?(&:temp_representative_email)
        # All is well, go to final check.
        redirect_to assessment_path(@assessment)
      else
        flash.now[:alert] = "Please provide the name and email of one representive for each location"
        render :new and return
      end
    end
  end

  private

  def find_assessment
    @assessment = current_user.owner_of.assessments.find params[:assessment_id]
  end

  def find_organisation
    @organisation = current_user.owner_of
  end

  def find_locations
    @locations = @organisation.locations.includes(:representative)
  end
end
