class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :invitable, :database_authenticatable, :registerable, :trackable,
    :recoverable, :rememberable, :validatable, :confirmable, :zxcvbnable

  has_many :self_assessments, dependent: :destroy

  has_one :owner_of,
    class_name: 'Organisation',
    inverse_of: :owner,
    foreign_key: :owner_id,
    dependent: :destroy

  # A user might be a rep for one or more of their organisation's locations.
  # TODO: We don't sanity check that they're not accidentally a rep for two
  # different organisations, which would make the system behave unexpectedly.
  has_many :representative_for,
    class_name: 'Location',
    inverse_of: :representative,
    foreign_key: :representative_id,
    dependent: :nullify

  belongs_to :viewable_organisation,
    optional: true,
    class_name: 'Organisation',
    foreign_key: :viewable_organisation_id

  has_many :action_plan_items,
    inverse_of: :created_by,
    foreign_key: :created_by_id,
    dependent: :destroy

  def owner_of?(organisation)
    owner_of && owner_of == organisation
  end

  def assoc_with_another_org?(other_org)
    organisation != other_org
  end

  def organisation
    owner_of || representative_for.last&.assessment&.organisation || viewable_organisation
  end

  # Use this to enable certain features for devs (like rack-mini-profiler)
  def developer?
    email.ends_with?('@thegec.education')
  end

  def current_assessment
    organisation&.current_assessment
  end

  def incomplete_self_assessments
    representative_for.includes(:self_assessment_submission).where(submissions: { submitted_at: nil })
  end

  def can_complete_self_assessment_for?(organisation, assessment)
    assessment.representatives.include?(self) ||
      assessment.representatives.none? && owner_of == organisation
  end

  # last_otp_at only accurate to 30 seconds.
  def last_otp_was_at_sign_in?
    last_otp_at >= current_sign_in_at.to_i - 30
  end

  def should_sign_in_with_2fa?
    last_otp_at && !last_otp_was_at_sign_in?
  end

  # Only send password reset if invitation_token is empty.
  def send_reset_password_instructions
    super if invitation_token.nil?
  end

  def resend_confirmation_instructions
    super if invitation_token.nil?
  end

  def non_owner_rep?
    owner_of.nil? && representative_for.any?
  end

  # We cannot delete a user that is an owner of an organisation or a representative for a location.
  def deletable?
    !(owner_of.present? || representative_for.any?)
  end

  def owner?
    type == :owner
  end

  def type
    if owner_of.present?
      :owner
    elsif representative_for.any?
      :representative
    elsif viewable_organisation.present?
      :permitted_viewer
    else
      # NOTE: Ideally this shouldn't be returned but, as our current support
      #       processes have us meddling directly in the database, sometimes a
      #       user might end up without a type.
      :unknown
    end
  end

  # Returns a bool for whether a user is a representative/champion who has
  # not accepted their invite email.
  def unaccepted_rep?
    type == :representative && !invitation_accepted?
  end

  def mixpanel_user_role
    if type == :permitted_viewer
      'Viewer'
    else
      type.to_s.capitalize
    end
  end

  def mixpanel_user_id
    "user-#{id}"
  end
end
