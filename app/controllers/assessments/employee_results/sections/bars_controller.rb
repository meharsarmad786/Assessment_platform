# TODO: Maybe this is too nested?
#
# For lazy-loading bars of results
class Assessments::EmployeeResults::Sections::BarsController < ApplicationController
  before_action :load_assessment, :load_section, :load_aggregated_answers

  # For displaying a proper bar of section results e.g. with numbers on it
  def show
    # This will go away when we remove this kind of filtering.
    # Check that there are enough results to even allow filtering.
    @filtering_available = total >= Rails.configuration.minimum_granularity

    @filter_fields = AggregatedAnswer.filterable_attributes
    if @filtering_available
      filters = {}
      @filter_fields.each do |field|
        filters[field] = params[field] if params[field].present?
      end
      @aggregated_answers = @aggregated_answers.where filters

      # Check again that they've not found the needle in the haystack
      if @aggregated_answers.any? && total < Rails.configuration.minimum_granularity
        @aggregated_answers = AggregatedAnswer.none
      end
    end

    render layout: false
  end

  # For displaying a mini preview bar of section results e.g. on the dashboard
  def preview
    # These are never filtered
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

  def load_section
    @section = Section.find params[:section_id]
  end

  # TODO: We should filters these to the section _here_ not in the view/colour bar. Surely?
  def load_aggregated_answers
    @aggregated_answers = @assessment.aggregated_answers
  end

  # TODO: This is copy-pasted from EmployeeResultsController but is only really
  # to do with the old-school filtering
  def total
    # Pick a random question
    question_id = @aggregated_answers.limit(1).first.question_id

    # Sum number of responses
    @aggregated_answers.where(question_id: question_id).sum('num_of_responses')
  end
end
