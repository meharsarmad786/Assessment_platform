# We might need this...
# require 'mixpanel-ruby'

if Rails.env.test?
  $tracker_log = []
  $tracker = Mixpanel::Tracker.new(Rails.application.credentials[:mixpanel_token]) do |type, message|
    $tracker_log << { type: type, message: message }
  end
else
  $tracker = Mixpanel::Tracker.new(Rails.application.credentials[:mixpanel_token]) do |type, message|
    # SendMixpanelEventWorker.perform_async(type, message)
  end
end
