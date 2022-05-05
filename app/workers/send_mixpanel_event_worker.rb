# Public: Send events to Mixpanel.
class SendMixpanelEventWorker
  include Sidekiq::Worker
  sidekiq_options queue: 'mixpanel'

  def perform(type, message)
    mixpanel = Mixpanel::Consumer.new
    mixpanel.send! type, message
  end
end
