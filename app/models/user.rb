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
end
