# For rendering a section (via a turbo-frame)
class Assessments::EmployeeResults::SectionsController < ApplicationController
  # TODO: Copying from other controllers in this folder
  before_action :authenticate_user!, :find_organisation!, :load_assessment, :ensure_assessment_is_paid!, :load_section, :load_aggregated_answers

  def show
    @important_questions = ImportantQuestions.new @assessment

    render layout: false
  end

  private

  # You can view section bars for an assessment if:
  # - you're the owner
  # - you're a viewer
  #
  # TODO: I'm probably going to need this some more and maybe it could become
  # a query class, or method on user, or something.
  def load_assessment
    # Compose together...
    assessments = Assessment.none

    # Owned assessments
    if current_user.owner_of.present?
      assessments = Assessment.where(organisation: current_user.owner_of)
    end

    # And viewable ones
    if current_user.viewable_organisation.present?
      assessments = assessments.or(
        Assessment.where(organisation: current_user.viewable_organisation)
      )
    end

    # Now check the ID
    @assessment = assessments.find params[:assessment_id]
  end

  def load_aggregated_answers
    @aggregated_answers = @assessment.aggregated_answers
  end

  def load_section
    @section = Section.find params[:id]
  end

  # For old-school filtering
  def total
    # Sum number of responses
    @aggregated_answers.sum('num_of_responses')
  end

  # Copied from EmployeeResultsController
  def find_organisation!
    @organisation = current_user.owner_of || current_user.viewable_organisation

    unless @organisation
      flash[:alert] = 'You must be signed in as the owner of an organisation '\
                      'in order to view assessment results'
      redirect_to root_path
    end
  end
end
