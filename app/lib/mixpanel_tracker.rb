# Wrapper around Mixpanel events
class MixpanelTracker
  class << self
    def track_sign_up(user, remote_ip)
      # people properties
      $tracker.people.set(user.id, {
        '$email': user.email,
        '$created': user.created_at,
        'Organisation Type': user.organisation.organisation_type,
        'Organisation Name': user.organisation.name,
        'User Role': 'Owner'
      })

      # track the event + super properties... (we will register them manually with every event)
      $tracker.track(user.id, 'Sign Up', {
        '$email': user.email,
        'User Role': 'Owner'
      }, remote_ip)
    end

    def track_sign_in(user, remote_ip)
      # set the user id for Users and Employees
      user_id = mixpanel_user_id(user)

      # people properties
      $tracker.people.set_once(user_id, {
        'First Login': Date.current
      })
      $tracker.people.set(user_id, {
        '$email': user.email,
        'Last Login': Date.current,
        'Organisation Name': user.organisation.name,
        'Organisation Type': user.organisation.organisation_type
      })

      # increment number of logins
      $tracker.people.increment(user_id, {
        'Number of Logins': 1
      })

      # track the event
      $tracker.track(user_id, 'Log In', {
        'User Role': mixpanel_user_role(user)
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
