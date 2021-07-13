class Assessments::SelfAssessmentResultsController < ApplicationController
  before_action :authenticate_user!, :find_organisation!, :find_assessment!
  before_action :ensure_assessment_is_paid!

  def index
    survey_ids = @assessment.surveys.pluck(:id)
    @sections = Section.representative.joins(:survey)
      .where(survey: { id: survey_ids, organisation_type: @organisation.organisation_type })
    # Fetch the reps, because an organisation can have locations but still have
    # only one self assessment. If that's the case, the results can't be
    # filtered.
    @representatives = @assessment.organisation.representatives
    @locations = @assessment.organisation.locations

    @self_assessments = @assessment.self_assessments.submitted

    if params[:locations].present?
      ids = params[:locations]
      @self_assessments = @self_assessments
        .includes(:submission)
        .where(submissions: { location_id: ids })
      @locations = @locations.select { |location| ids.include? location.id.to_s }
    end

    @self_assessment_overview = SelfAssessmentOverview.new(
      @self_assessments, @assessment
    )

    resource_type = @organisation.school? ? 'Education' : 'Business'
    @resources = Resource.all resource_type
  end

  private

  def find_organisation!
    @organisation = current_user.owner_of || current_user.viewable_organisation

    unless @organisation
      flash[:alert] = 'You must be signed in as the owner of an organisation '\
                      'in order to view assessment results'
      redirect_to root_path
    end
  end

  def find_assessment!
    @assessment = @organisation.assessments.find params[:assessment_id]
  end
end
