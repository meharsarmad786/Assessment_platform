# Public: Send events to Mixpanel.
class SendMixpanelEventWorker
  include Sidekiq::Worker

  def perform(type, message)
    mixpanel = Mixpanel::Consumer.new
    mixpanel.send! type, message
  end
end
