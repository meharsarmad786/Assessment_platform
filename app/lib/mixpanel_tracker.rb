# Wrapper around Mixpanel events
class MixpanelTracker
  def self.track_sign_up(user, _remote_ip)
    # people properties
    $tracker.people.set(user.id, {
      '$email': user.email,
      '$created': user.created_at,
      'Organisation Type': user.organisation.organisation_type,
      'Organisation Name': user.organisation.name,
      'User Role': 'Owner'
    })
    # how to track super properties?
    # there is .register in JavaScript, haven't seen it in Ruby docs :/

    # track the event
    # remote_ip????????
    $tracker.track(user.id, 'Sign Up', {}, _remote_ip = nil)
  end
end
