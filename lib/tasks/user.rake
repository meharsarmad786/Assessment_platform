require 'io/console'

namespace :user do
  desc "Create a user, organisation and assessment. This task auto-confirms the user and skips the stripe payment."
  task :register => :environment do
    puts "Create User:"

    $stdout.print "Enter email "
    email = $stdin.gets
    email.strip!
    abort "\nError: email required" unless email.present?

    $stdout.print "Enter password "
    password = $stdin.noecho(&:gets)
    password.strip!
    abort "\nError: password required" unless password.present?

    # the user will need to set up OTP when they first log in
    # if we are running this task in a live environment for a client account
    # we will need to share the password securely and they can reset it
    user = User.new(email: email, password: password, otp_enabled: true)
    if user.save
      puts "\nUser created."

      puts "User confirmed." if user.confirm
    else
      abort "\nCould not create user: \n#{user.errors.full_messages}"
    end

    puts "\nCreate Organisation:"

    $stdout.print "Enter the organisation name "
    organisation_name = $stdin.gets.strip!
    abort "\nError: name required" unless organisation_name.present?

    $stdout.print "Enter 0 for Business or 1 for School "
    organisation_type = $stdin.gets.strip!
    abort "\nError: invalid response" unless ["0", "1"].include? organisation_type

    $stdout.print "Enter the number of respondents "
    response = $stdin.gets.strip!
    num_respondents = response.to_i

    # Parse the user's email address to add it to the permitted domains for the
    # organisation.
    parsed_email = Mail::Address.new(user.email)

    organisation = user.build_owner_of(
      name: organisation_name,
      organisation_type: organisation_type.to_i,
      permitted_domains: parsed_email.domain)

    if organisation.save
      puts "\nOrganisation created."
    else
      abort "\nCould not create Organisation: \n#{organisation.errors.full_messages}"
    end

    assessment = organisation.assessments.new(num_of_respondents: num_respondents)

    if assessment.save
      puts "Assessment created."
    else
      abort "\nCould not create Assessment: \n#{assessment.errors.full_messages}"
    end

    $stdout.print "Would you like to continue with more setup or start testing from here? (quit/q to leave or any other key to continue) "
    should_quit = $stdin.gest.strip!

    if should_quit
      puts "More tasks: "
      puts "rake user:skip_stripe"
      puts "rake user:complete_self_assessment"
      next
    end

    $stdout.print "Would you like to bypass the stripe payment? (y/n) "
    stripe_response = $stdin.gest.strip!
    if stripe_response.downcase == 'y'
      puts "\nBypassing stripe.."
      skip_stripe!(user)
    end

    $stdout.print "Would you like to generate a complete self-assessment now? (y/n) "
    self_assessment_response = $stdin.gest.strip!
    if self_assessment_response.downcase == 'y'
      puts "\nGenerating self-assessment.."
      complete_self_assessment(organisation, assessment)
    end
  end

  desc "Push a user passed the stripe payment."
  task :skip_stripe => :environment do
    $stdout.print "Enter email: "
    email = $stdin.gets
    email.strip!

    user = User.find_by(email: email)
    abort "Could not find user with that email" unless user.present?

    if skip_stripe!(user)
      puts "\nSuccess :)"
    else
      puts "\nFailed"
    end
  end

  desc "Generate a completed self assessment for a user's organisation."
  task :complete_self_assessment => :environment do
    $stdout.print "Enter email: "
    email = $stdin.gets
    email.strip!

    user = User.find_by(email: email)
    abort "Could not find user with that email" unless user.present?

    organisation = user.owner_of
    abort "Could not find organisation for this user" unless organisation.present?

    assessment = organisation.assessments.last
    abort "Could not find assessment for this user" unless assessment.present?

    complete_self_assessment(organisation, assessment)
  end
end

# bypass the payment
def skip_stripe!(user)
  assessment = user.owner_of.assessments.last
  if assessment.state_machine.can_transition_to? :setting_up
    assessment.transition_to! :setting_up
  else
    false
  end
end

# create some test departments and locations
# no representatives added
def complete_self_assessment(organisation, assessment)
  organisation.locations.create!(name: 'London')
  organisation.locations.create!(name: 'Berlin')

  organisation.departments.create!(name: 'Marketing')
  organisation.departments.create!(name: 'Sales')

  assessment.transition_to :employee_assessment_launched

  # create/edit the organisation profile
end
