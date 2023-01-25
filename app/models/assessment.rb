class Assessment < ApplicationRecord
  belongs_to :organisation

  has_many :locations, dependent: :destroy
  has_many :representatives, through: :locations

  has_many :departments, dependent: :destroy
  has_many :assessment_transitions, autosave: false, dependent: :destroy
  has_many :assessment_surveys, dependent: :destroy
  has_many :surveys, through: :assessment_surveys
  has_one :representative_assessment_survey, -> { representative }, class_name: 'AssessmentSurvey'
  has_one :representative_survey, through: :representative_assessment_survey, source: :survey, class_name: 'Survey'
  has_one :employee_assessment_survey, -> { employee }, class_name: 'AssessmentSurvey'
  has_one :employee_survey, through: :employee_assessment_survey, source: :survey, class_name: 'Survey'

  has_many :submissions, dependent: :destroy
  has_many :self_assessments, through: :submissions, source: :result, source_type: 'SelfAssessment'
  has_many :staff_surveys, through: :submissions, source: :result, source_type: 'StaffSurvey'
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

  # This state is for tracking the state of student surveys. I chose not to extend the state_machine
  # because a lot of logic is hanging on the final state being employee_assessment_processed
  # and I don't have time to check each one and refactor. We can potentially transition to using
  # that state_machine for students as well.
  # student_survey_state will be nil until launched, it remains launched while in progress and then
  # finally closed. Please feel free to extend these states if required team!
  validates :student_survey_state, inclusion: {
    in: %w(launched closed),
    allow_blank: true
  }

  scope :completed, -> {
    joins(:assessment_transitions)
      .where(assessment_transitions: { to_state: 'employee_assessment_processed' })
  }

  def state_machine
    @state_machine ||= AssessmentStateMachine.new(self, transition_class: AssessmentTransition)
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

  def student_surveys_enabled?
    organisation.student_surveys_enabled_at.present?
  end

  def staff_assessment_completed?
    current_state == 'employee_assessment_processed'
  end

  def student_surveys_launchable?
    student_surveys_enabled? &&
    staff_assessment_completed? &&
    student_survey_state.nil?
  end

  def student_surveys_launched?
    student_surveys_enabled? && student_survey_state == 'launched'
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
