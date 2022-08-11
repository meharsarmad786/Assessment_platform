# For all feature tests.

# Finds a relevant part of the message that is sent to Mixpanel.
# First argument is sent as a symbol, and can be either :event (for event properties) or :profile_update (for profile properties).
# Second argument comes as a string and is not needed when looking for event properties.
# When looking for profile update with $set, please pass it as '"$set"' - this is to distinguish $set from $set_once.
def parse_mixpanel_message(type, method = nil)
  tracked_event = $tracker_log.find do |event|
    if method
      event[:type] == type &&
      event[:message].include?(method)
    else
      event[:type] == type
    end
  end
  return {} unless tracked_event.present?

  JSON.parse(tracked_event[:message])
end
