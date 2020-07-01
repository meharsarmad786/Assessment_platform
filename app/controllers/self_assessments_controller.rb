class SelfAssessmentsController < ApplicationController
  before_action :authenticate_user!
  before_action :find_assessment_and_organisation

  # For organisation owners this is a chance to tell us a bit about their
  # organisation and some other information (e.g. whether they are female led).
  # A representative may not need to go via this route at all; TBD when we get
  # reps in.
  def new
    @self_assessment = @assessment.self_assessments.new
    @total_sections = Section.where(survey: :representative).count
    @industries = Industry.names
  end

  # Kick-off a self-assessment. All our self-assessments are for organisation
  # owners right now, so this has lots of stuff about organisation modifying,
  # and covers saving the answers to the questions only the owner will answer.
  # Later we'll probably need to turn this into something a bit fancier when
  # both reps & owners are coming through this process, as above.
  def create
    ActiveRecord::Base.transaction do
      @self_assessment = current_user.self_assessments.create(self_assessment_params)
      Submission.create!(result: @self_assessment, assessment: @assessment)
      @organisation.update organisation_params

      if !@self_assessment.persisted? && !@organisation.persisted?
        raise ActiveRecord::Rollback
      end
    end

    if @self_assessment.errors.any? || @organisation.errors.any?
      render :new
      return
    end

    redirect_to self_assessment_section_path(@self_assessment, 1)
  end

  private

  def find_assessment_and_organisation
    @assessment = Assessment.find params[:assessment_id]
    @organisation = @assessment.organisation
  end

  def self_assessment_params
    params.require(:self_assessment).permit(
      :gender_pay_gap, :female_led, :equal_leadership, :equal_management
    )
  end

  def organisation_params
    params.require(:organisation).permit(
      :name, :industry, :reason_for_signup
    )
  end
end
