# Wrapper around Mixpanel events
class MixpanelTracker
  class << self
    def track_sign_up(user, remote_ip)
      user_id = mixpanel_user_id(user)
      user_role = mixpanel_user_role(user)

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

    def track_sign_in(user, remote_ip)
      user_id = mixpanel_user_id(user)
      user_role = mixpanel_user_role(user)

      # people properties
      $tracker.people.set_once(user_id, {
        'First Login': Date.current
      })
      $tracker.people.set(user_id, {
        '$email': user.email,
        'Last Login': Date.current,
        'Organisation Name': user.organisation.name,
        'Organisation Type': user.organisation.organisation_type.capitalize,
        'User Role': user_role
      })

      # increment number of logins
      $tracker.people.increment(user_id, {
        'Number of Logins': 1
      })

      # track the event + super properties... (we will register them manually with every event)
      $tracker.track(user_id, 'Log In', {
        '$email': user.email,
        'User Role': user_role
      }, remote_ip)
    end

    def track_view_resource(user, resource, remote_ip, options = {})
      user_id = mixpanel_user_id(user)
      user_role = mixpanel_user_role(user)

      $tracker.people.set_once(user_id, {
        'First Resource Viewed': Date.current
      })

      $tracker.people.set(user_id, {
        '$email': user.email,
        'User Role': user_role,
        'Organisation Type': user.organisation.organisation_type.capitalize,
        'Last Resource Viewed': Date.current
      })

      $tracker.people.increment(user_id, {
        '# of Resources Viewed': 1
      })

      $tracker.track(user_id, 'View Resource', {
        'Resource category': resource.category.map(&:name).join(', '),
        'Resource media type': resource.media_type.name,
        'Resource type': options.fetch(:resource_type),
        # 'Shown on dashboard': false,
        '$email': user.email,
        'User Role': user_role,
        'Organisation Type': user.organisation.organisation_type.capitalize
      }, remote_ip)
    end

    def track_view_results(user, assessment_type, remote_ip)
      user_id = mixpanel_user_id(user)
      user_role = mixpanel_user_role(user)

      $tracker.people.set_once(user_id, {
        'First results viewed': Date.current
      })

      $tracker.people.set(user_id, {
        '$email': user.email,
        'User Role': user_role,
        'Last results viewed': Date.current
      })

      $tracker.people.increment(user_id, {
        'Number of results viewed': 1
      })

      $tracker.track(user_id, 'View Results', {
        'Results type': assessment_type,
        '$email': user.email,
        'User role': user_role
      }, remote_ip)
    end

    private

    def mixpanel_user_role(user)
      if user.is_a?(Employee)
        'Employee'
      elsif user.is_a?(User)
        if user.type == :permitted_viewer
          'Viewer'
        else
          user.type.to_s.capitalize
        end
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
