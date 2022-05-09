# Wrapper around Mixpanel events
class MixpanelTracker
  def self.track_sign_up(user, remote_ip)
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
end
