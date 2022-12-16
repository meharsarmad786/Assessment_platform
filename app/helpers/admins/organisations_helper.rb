module Admins::OrganisationsHelper
  def display_organisation_type(organisation)
    organisation.school_type.present? ? organisation.school_type.titleize : 'School'
  end
end
