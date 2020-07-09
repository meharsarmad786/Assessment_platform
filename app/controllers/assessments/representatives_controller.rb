# Responsible for adding representatives to an assessment.
class Assessments::RepresentativesController < ApplicationController
  before_action :authenticate_user!
  before_action :find_assessment, :find_organisation, :find_locations

  def new
    @representatives_added = @locations.any? &:representative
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

        user = User.find_or_initialize_by(email: email)
        user.name = name

        # TODO: don't set users' password to 'password'! I _think_ this is
        # covered by https://www.pivotaltracker.com/story/show/173332999, so
        # leaving this hack for now.
        unless user.persisted?
          password = Devise.friendly_token
          user.reset_password(password, password)
        end

        user.save!
        location.update!(representative: user)
      end

      if @locations.all? &:representative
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
