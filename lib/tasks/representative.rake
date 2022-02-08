namespace :representative do
  desc 'Reinvite a representative.'
  task reinvite: :environment do
    email = begin
      ENV.fetch('EMAIL')
    rescue
      abort('Please specify an EMAIL.')
    end

    puts 'This will invalidate the existing invitation and send a new invite email'
    puts 'for each location the representative is associated with.'
    print 'Are you sure? (enter to continue, ctrl+c to cancel) > '
    STDIN.gets

    # Make sure the user is a rep
    user = User.find_by(email: email)
    abort 'User not found' unless user
    abort 'User is not a representative' unless user.representative_for.any?

    # Don't send the default invitation email
    user.skip_invitation = true
    # Normally you pass in a user to this...Hopefully OK without otherwise
    # I'll use the organisation owner I guess.
    user.invite!

    user.representative_for.find_each do |location|
      puts "Inviting #{user.email} to complete self-assessment for #{location.name}"
      mail = RepresentativeMailer.launch_self_assessment(user.id, location.id, token: user.raw_invitation_token)
      mail.deliver_now
    end
  end
end
