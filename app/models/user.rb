class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable, :confirmable

  has_many :self_assessments

  has_one :owner_of,
    class_name: 'Organisation',
    inverse_of: :owner,
    foreign_key: :owner_id

  has_one :representative_for,
    class_name: 'Location',
    inverse_of: :representative,
    foreign_key: :representative_id

  # Use this to enable certain features for devs (like rack-mini-profiler)
  def developer?
    email.ends_with?('@pixielabs.io')
  end
end
