class Assessments::SelfAssessmentResultsController < ApplicationController
  include HasFilterableParams

  before_action :authenticate_user!, :find_organisation!, :find_assessment!
  before_action :ensure_assessment_is_paid!
  before_action :find_completed_assessments!, only: [:index]
  after_action :track_view_results, only: :index

  def index
    @sections = Section.representative.joins(:survey)
      .where(survey: { id: @assessment.representative_survey, organisation_type: @organisation.organisation_type })
      .order(:number)
    @representatives = @assessment.representatives
    @locations = @assessment.locations
    # An organisation can have locations but still have only one self
    # assessment. If that's the case, the results can't be filtered.
    @filterable_by_location = @locations.any? && @representatives.any?

    @self_assessments = @assessment.self_assessments.submitted

    if current_user.owner_of.present?
      if params[:location].present?
        @location = Location.find(params[:location])
        @self_assessments = @self_assessments
          .includes(:submission)
          .where(submissions: { location_id: params[:location] })
      end
    elsif current_user.representative_for.present?
      @locations = @locations.where(representative: current_user)
      @location = if params[:location].present?
        Location.find(params[:location])
      else
        @locations.first
      end

      @self_assessments = @self_assessments
        .includes(:submission)
        .where(submissions: { location_id: @location })
        .where(user: current_user)
    end

    @self_assessment_overview = SelfAssessmentOverview.new(
      @self_assessments, @assessment
    )

    resource_type = @organisation.school? ? 'Education' : 'Business'
    @resources = Resource.all resource_type
  end

  private

  def find_organisation!
    @organisation = current_user.organisation || current_user.viewable_organisation

    unless @organisation
      flash[:alert] = 'You must be signed in as the owner of an organisation '\
                      'or a representative of the organisation in order to '\
                      'view assessment results'
      redirect_to root_path
    end
  end

  def find_assessment!
    @assessment = @organisation.assessments.find params[:assessment_id]
  end

  def find_completed_assessments!
    @completed_assessments = @organisation.assessments
      .joins(:assessment_transitions)
      .where(assessment_transitions: { to_state: 'self_assessment_closed' })
      .order(:created_at)
  end

  def track_view_results
    MixpanelTracker.track_view_results(current_user, 'Self assessment', request.remote_ip) unless current_admin
  end
end
