namespace :setup do
  # Use this to pretend like a company answered their assessment ages ago and
  # is now ready to run a second assessment
  desc "Transport an assessment to the past and expire an organisation's membership"
  task time_travel: :environment do
    owner_email = ENV['OWNER_EMAIL']
    abort 'Supply an OWNER_EMAIL' unless owner_email.present?

    user = User.find_by!(email: owner_email)
    organisation = user.owner_of
    abort 'User is not an owner of an organisation' unless organisation

    assessment = organisation.current_assessment
    abort 'Organisation has no current assessment' unless assessment

    puts "Teleporting #{organisation.name}'s current assessment to 1 year ago"
    assessment.update!(created_at: 1.year.ago)

    puts 'Marking their membership as expired'
    organisation.update!(membership_active_until: 1.minute.ago)
  end
end
