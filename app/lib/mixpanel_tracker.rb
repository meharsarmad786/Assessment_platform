# Wrapper around Mixpanel events
class MixpanelTracker
  class << self
    def track_sign_up(user, remote_ip)
      user_role = mixpanel_user_role(user)
      user_id = mixpanel_user_id(user)

      # people properties
      $tracker.people.set(user_id, {
        '$email': user.email,
        '$created': user.created_at,
        'Organisation Type': user.organisation.organisation_type.capitalize,
        'Organisation Name': user.organisation.name,
        'User Role': user_role
      })

      # track the event + super properties... (we will register them manually with every event)
      $tracker.track(user_id, 'Sign Up', {
        '$email': user.email,
        'User Role': user_role
      }, remote_ip)
    end

    private

    def mixpanel_user_role(user)
      if user.is_a?(Employee)
        'Employee'
      elsif user.is_a?(User)
        user.type.to_s.capitalize
      end
    end

    def mixpanel_user_id(user)
      if user.is_a?(User)
        "user-#{user.id}"
      elsif user.is_a?(Employee)
        "employee-#{user.id}"
      end
    end
  end
end
