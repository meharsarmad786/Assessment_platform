# Responsible for adding representatives to an assessment.
class Assessments::RepresentativesController < ApplicationController
  before_action :find_assessment, :find_organisation, :find_locations

  def new; end

  def create
    if params[:representatives] == 'no'
      redirect_to assessment_path(@assessment)
    end

    if params[:representatives] == 'yes'

      ActiveRecord::Base.transaction do
        params[:locations].each do |id, rep|
          location = @locations.find(id)
          name = rep["name"]
          email = rep["email"]

          user = User.find_or_initialize_by(email: email)

          # Eugh, this means if the user already exists, e.g. it's the current
          # user, then we're updating their name...
          user.name = name

          # TODO: don't set users' password to 'password'! I _think_ this is
          # covered by https://www.pivotaltracker.com/story/show/173332999, so
          # leaving this hack for now.
          unless user.persisted?
            user.reset_password('password', 'password')
          end

          user.save!
          location.update!(representative: user)
        end
      end

      redirect_to assessment_path(@assessment)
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
    @locations = @organisation.locations
  end
end
