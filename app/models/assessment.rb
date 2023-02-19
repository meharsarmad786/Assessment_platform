class Assessment < ApplicationRecord
  belongs_to :organisation

  has_many :locations, dependent: :destroy
  has_many :representatives, through: :locations

  has_many :departments, dependent: :destroy
  has_many :assessment_transitions, autosave: false, dependent: :destroy
  has_many :assessment_surveys, dependent: :destroy
  has_many :surveys, through: :assessment_surveys
  has_one :representative_assessment_survey, -> { representative }, class_name: 'AssessmentSurvey'
  has_one :employee_assessment_survey, -> { employee }, class_name: 'AssessmentSurvey'
  alias_method :staff_assessment_survey, :employee_assessment_survey # TODO: replace employee_assessment_survey with staff_assessment_survey.
  has_one :student_assessment_survey, -> { student }, class_name: 'AssessmentSurvey'
  has_one :representative_survey, through: :representative_assessment_survey, source: :survey, class_name: 'Survey'
  has_one :employee_survey, through: :employee_assessment_survey, source: :survey, class_name: 'Survey'
  alias_method :staff_survey, :employee_survey # TODO: replace employee_survey with staff_survey.
  has_one :student_survey, through: :student_assessment_survey, source: :survey, class_name: 'Survey'

  has_many :submissions, dependent: :destroy
  has_many :self_assessments, through: :submissions, source: :result, source_type: 'SelfAssessment'
  has_many :staff_surveys, through: :submissions, source: :result, source_type: 'StaffSurvey'
  has_many :student_surveys, through: :submissions, source: :result, source_type: 'StudentSurvey'
  has_many :aggregated_answers, dependent: :destroy

  # If an assessment has no locations it can have a country associated with it.
  belongs_to :country, optional: true

  include Statesman::Adapters::ActiveRecordQueries[
    transition_class: AssessmentTransition,
    initial_state: :setting_up
  ]

  validates :num_of_respondents, numericality: { greater_than: 0 }

  delegate :transition_to!, :transition_to, :current_state, :in_state?, :last_transition, to: :state_machine

  validates :gender_pay_gap, numericality: true, allow_nil: true

  # Assessments must have two surveys
  validates :representative_survey, :employee_survey, presence: true

  validates_numericality_of :students_on_role, greater_than: 0, if: proc { |assessment|
    assessment.organisation&.student_surveys_enabled?
  }

  scope :completed, -> {
    joins(:assessment_transitions)
      .where(assessment_transitions: { to_state: 'employee_assessment_processed' })
  }

  def state_machine
    @state_machine ||= AssessmentStateMachine.new(self, transition_class: AssessmentTransition)
  end

  def latest_state
    return '' if organisation.membership_active_until < Time.current
    return student_survey_state if current_state == 'employee_assessment_processed' && student_surveys_launched?

    current_state
  end

  def student_survey_state
    state = 'student_survey_not_enabled'
    state = 'student_survey_enabled' if student_surveys_enabled?
    state = 'student_survey_launched' if student_surveys_launched?
    state = 'student_survey_closed' if student_surveys_closed?
    state = 'student_survey_processed' if student_surveys_processed?
    state
  end

  def additional_information_complete?
    country_required = locations.none?
    !(
      (country_required && country.blank?) || gender_pay_gap.blank? || age_phase.blank? ||
      students_on_role.blank? || full_time_staff.blank? ||
      part_time_staff.blank? || cluster_is_using_gec.nil? ||
      existing_equalities_policy.nil? || focusing_on_whole_setting.blank?
    )
  end

  # Public: Resets a student survey for you to test things.
  #
  # Returns nothing.
  def reset_student_survey!
    raise 'Not intended for production' unless Rails.env.development?

    update!(student_survey_launched_at: Time.current, student_survey_closed_at: nil, student_survey_processed_at: nil)
    student_surveys.destroy_all
    aggregated_answers.student.destroy_all

    nil
  end

  # Public: Launch the student survey.
  #
  # Only launches if launchable (see related method).
  #
  # Only associates assessment with a student survey if it hasn't been yet.
  #
  # Returns false if failing initial conditions, or otherwise returns outcome of the record update.
  def launch_student_survey!
    if student_surveys_launchable?
      update_params = {
        student_survey_launched_at: Time.current
      }
      update_params[:student_survey] = ActiveSurvey.find_by(respondent_type: :student).survey unless student_survey
      update(update_params)
    else
      errors.add(
        :student_survey_launched_at,
        'Unable to launch student surveys. Please ensure student surveys are enabled and staff surveys are closed.'
      )
      false
    end
  end

  # Public: Close the student survey.
  #
  # Only closes if launched and if students have submitted any responses.
  # It also triggers a background job to transform student's responses into aggregated responses.
  #
  # Returns false if failing initial conditions, or otherwise returns outcome of ProcessStudentSurveyWorker.perform_async.
  def close_student_survey!
    if student_surveys_launched? && student_surveys.submitted.any?
      update(student_survey_closed_at: Time.current)
      ProcessStudentSurveyWorker.perform_async(id)
    else
      errors.add(
        :student_survey_closed_at,
        'Unable to close student surveys. Please ensure student surveys are launched and students have responded.'
      )
      false
    end
  end

  # Public: Determine if a student survey has been enabled against the organisation.
  #
  # Returns a boolean to represent whether a student survey has been enabled.
  def student_surveys_enabled?
    organisation.student_surveys_enabled?
  end

  def staff_assessment_completed?
    current_state == 'employee_assessment_processed'
  end

  # Public: Determine if a student survey can be launched:
  #
  # * If the assessment for staff has been completed.
  # * If student surveys are enabled against the organisation.
  # * If the student survey has not already been launched.
  #
  # Returns a boolean to represent the above conditions.
  def student_surveys_launchable?
    staff_assessment_completed? &&
    student_surveys_enabled? &&
    !student_surveys_launched?
  end

  # Public: Determine if a student survey has been launched.
  #
  # Returns a boolean to represent whether a student survey has been launched.
  def student_surveys_launched?
    student_survey_launched_at.present? && student_survey_launched_at <= Time.current
  end

  # Public: Determine if a student survey has been closed.
  #
  # Returns a boolean to represent whether a student survey has been closed.
  def student_surveys_closed?
    student_survey_closed_at.present? && student_survey_closed_at <= Time.current
  end

  # Public: Determine if a student survey has been processed.
  #
  # Returns a boolean to represent whether a student survey has been processed.
  def student_surveys_processed?
    student_survey_processed_at.present? && student_survey_processed_at <= Time.current
  end

  # Check whether all the self-assessments have been submitted for this
  # assessment. If there are no reps, then there should only be one
  # self-assessment for the entire organisation. Otherwise there should be one
  # per rep.
  def self_assessment_complete?
    submitted_assessments = self_assessments.submitted

    return false if submitted_assessments.none?

    if representatives.none?
      submitted_assessments.any?
    else
      locations.size == submitted_assessments.size
    end
  end

  # Nice accessor methods for determining whether a mark falls into a bronze_mover,
  # silver_shaker, or gold_groundbreaker category.
  def grade
    return 'bronze' if bronze?
    return 'silver' if silver?
    return 'gold' if gold?
  end

  def bronze?
    mark_within_bounds(60, 70)
  end

  def silver?
    mark_within_bounds(70, 80)
  end

  # Using 101 due to the strict less than condition in #mark_within_bounds.
  def gold?
    mark_within_bounds(80, 101)
  end

  def paid?
    !in_state? :unpaid
  end

  # Determines whether the official member badge is downloadable.
  # Self assessment must be completed in the current year.
  def self_assessment_completed_this_year?
    ['self_assessment_closed', 'employee_assessment_launched', 'employee_assessment_closed', 'employee_assessment_processed'].include?(current_state) &&
    state_machine.last_transition.created_at.year == Time.current.year
  end

  # Determines whether the gold, silver or bronze badges are downloadable.
  # The latest employee/staff assessment must be closed and processed in the current year.
  def employee_assessment_completed_this_year?
    current_state == 'employee_assessment_processed' &&
    state_machine.last_transition.created_at.year == Time.current.year
  end

  private

  def mark_within_bounds(lower_bound, upper_bound)
    mark && mark >= lower_bound && mark < upper_bound
  end
end
