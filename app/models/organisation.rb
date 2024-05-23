class Organisation < ApplicationRecord
  belongs_to :owner, class_name: 'User', inverse_of: :owner_of

  enum student_body_makeup: { mixed_sex: 0, single_sex: 1 }

  has_many :assessments, dependent: :destroy
  has_many :employees, dependent: :destroy
  has_many :students, dependent: :destroy
  has_one :current_assessment,
    ->(organisation) { organisation.assessments.order(created_at: :desc) },
    class_name: 'Assessment'

  has_many :viewers, class_name: 'User', foreign_key: :viewable_organisation_id, dependent: :nullify
  has_many :action_plan_items, dependent: :destroy

  validates :name, presence: true
  validates :reason_for_signup, :educational_setting_type, :website, :cluster_chain_or_mat, :student_body_makeup, :reason_for_signup, :represented_organisation, presence: true, allow_nil: true
  validates :owner_is_senior, inclusion: { in: [true, nil] }

  validates :permitted_domains, presence: true
  validates :wonde_id, uniqueness: { message: I18n.t('activerecord.errors.models.organisation.attributes.wonde_id.uniqueness') }, allow_blank: true
  validates :wonde_id, presence: true, if: :wonde_enabled?

  def student_surveys_enabled?
    student_surveys_enabled_at.present? && student_surveys_enabled_at <= Time.now
  end

  def enable_student_surveys!
    update!(student_surveys_enabled_at: Time.now)
  end

  def disable_student_surveys!
    update!(student_surveys_enabled_at: nil)
  end

  def users
    owner = User.where(owner_of: self)
    all_users = owner + viewers + current_reps
    # return as active record relation to allow querying
    User.where(id: all_users.uniq.pluck(:id))
  end

  def current_reps
    current_assessment&.representatives || User.none
  end

  def locations
    current_assessment&.locations || Location.none
  end

  def departments
    current_assessment&.departments || Department.none
  end

  def mat?
    school_type == 'multi_academy_trust'
  end

  def most_recent_employee_assessment
    assessments
      .in_state('employee_assessment_processed')
      .order(created_at: :desc)
      .first
  end

  def most_recent_self_assessment
    assessments
      .in_state(
        'self_assessment_closed',
        'employee_assessment_launched',
        'employee_assessment_closed',
        'employee_assessment_processed',
      )
      .order(created_at: :desc)
      .first
  end

  def latest_assessment_state
    current_assessment&.latest_state
  end

  # For friendly landing pages. By putting the ID at the start, it'll always
  # get converted to just an ID when looking up by ID.
  def to_param
    return "#{id}-#{name.parameterize}" if name.present?

    super
  end

  def about_information_complete?
    [
      educational_setting_type,
      website,
      cluster_chain_or_mat,
      student_body_makeup,
      reason_for_signup,
      represented_organisation
    ].all?(&:present?) && !!owner_is_senior
  end

  # Returns the permitted domains as an array of strings, stripped of whitespace.
  def permitted_domains_array
    permitted_domains.split(',').map(&:strip).uniq
  end

  def membership_active?
    membership_active_until > Date.today
  end

  def membership_about_to_expire_or_expired?
    membership_active_until < 8.weeks.from_now
  end

  def action_plan_summary_categories(user = nil)
    data = if user.nil?
      action_plan_items.group_by(&:category)
    else
      action_plan_items.where(created_by: user).group_by(&:category)
    end

    categories = Recommendation.categories.keys
    summary_categories = []

    categories.map do |category|
      if data[category].present?
        completed_count = data[category].count(&:completed?)
        total_count = data[category].count
        summary_categories << { name: category, total_count: total_count, completed_count: completed_count }
      else
        summary_categories << { name: category, total_count: 0, completed_count: 0 }
      end
    end

    summary_categories
  end
end
