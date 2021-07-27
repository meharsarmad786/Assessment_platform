class MembershipWorker
  include Sidekiq::Worker

  def perform(organisation)
    if organisation.membership_active_from >= 1.year.from_now
      return
    else
      organisation..update!(membership_active: false)
    end
  end
end
