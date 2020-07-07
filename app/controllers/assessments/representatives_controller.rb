# Responsible for adding representatives to an assessment.
class Assessments::RepresentativesController < ApplicationController
  before_action :find_assessment, :find_or_initialize_organisation

  def new
    @locations = @organisation.locations
  end

  def create
    if params[:representatives] == 'no'
      redirect_to assessment_path(@assessment)
    end
  end

  private

  def find_assessment
    @assessment = current_user.owner_of.assessments.find params[:assessment_id]
  end

  def find_or_initialize_organisation
    @organisation = current_user.owner_of || current_user.build_owner_of
  end

end
