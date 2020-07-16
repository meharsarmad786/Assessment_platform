class Organisation < ApplicationRecord
  belongs_to :owner, class_name: 'User', inverse_of: :owner_of
  has_many :assessments, dependent: :destroy
  has_many :employees, dependent: :destroy
  has_many :locations, dependent: :destroy, inverse_of: :organisation
  has_many :departments, dependent: :destroy, inverse_of: :organisation
  has_one :current_assessment,
    ->(organisation) { organisation.assessments.order(created_at: :desc) },
    class_name: 'Assessment'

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

  # Returns an array of hashes. Each hash is a Office location and the
  # representive's name. Returns nil if there are no reps.
  def representatives
    # If there are no locations, there cannot be any representatives
    unless locations
      return nil
    end

    representatives = []
    locations.each { |location|
      if location[:temp_representative_name]
        representatives.push({
          name: location[:temp_representative_name],
          location: location[:name]
        })
      end
    }

    # If there are no representatives then return nil.
    return representatives.length > 0 ? representatives : nil;
  end

end
