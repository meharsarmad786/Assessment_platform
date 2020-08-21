class Organisation < ApplicationRecord
  belongs_to :owner, class_name: 'User', inverse_of: :owner_of

  enum organisation_type: { business: 0, school: 1 }
  enum student_body_makeup: { mixed_sex: 0, single_sex: 1 }

  has_many :assessments, dependent: :destroy
  has_many :employees, dependent: :destroy
  has_many :locations, dependent: :destroy, inverse_of: :organisation
  has_many :departments, dependent: :destroy, inverse_of: :organisation
  has_one :current_assessment,
    ->(organisation) { organisation.assessments.order(created_at: :desc) },
    class_name: 'Assessment'
  has_many :representatives, through: :locations

  has_many :representatives, through: :locations

  validates :name, presence: true
  validates :industry, presence: true, allow_nil: true
  validates :reason_for_signup, :educational_setting_type, :urn, :website, :cluster_chain_or_mat, presence: true, allow_nil: true

  validates :permitted_domains, presence: true

  # For friendly landing pages. By putting the ID at the start, it'll always
  # get converted to just an ID when looking up by ID.
  def to_param
    return "#{id}-#{name.parameterize}" if name.present?
    super
  end

  # One day this'll be a permitted list, configured and stored in the DB, for
  # now we infer it from the owner.
  def domain
    # Needs to match MagicLinksController#create parsing.
    parsed_email = Mail::Address.new(owner.email)

    parsed_email.domain
  end

  def about_information_complete?
    case organisation_type
    when 'business'
      [industry, reason_for_signup].all?(&:present?)
    when 'school'
      [urn, educational_setting_type, website, cluster_chain_or_mat, student_body_makeup, reason_for_signup].all?(&:present?)
    end
  end

end
