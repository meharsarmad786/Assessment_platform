module Admins::OrganisationsHelper
  def user_options(organisation)
    organisation.users.collect { |user| [user.email, user.id] }
  end
end
