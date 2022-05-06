# Wrapper around Mixpanel events
class MixpanelTracker
  def self.track_sign_up(user_id, email, registration_date, organisation_type, organisation_name, user_role, options = {}, remote_ip = nil)
    tracker.people.set(user_id, {
      '$email_address': email,
      '$registration_date': registration_date,
      '$organisation_type': organisation_type,
      '$organisation_name': organisation_name,
      '$user_role': user_role
    })

    $tracker.track(user_id, email, registration_date, organisation_type, organisation_name, user_role, options, remote_ip)
  end
end
