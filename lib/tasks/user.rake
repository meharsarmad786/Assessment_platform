require 'io/console'

namespace :user do
  # the user will still need to set up OTP when they first log in
  # if we are running this task in a live environment for a client
  # we will need to share the password with them securely and they can reset it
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

    exit if stop_here?

    $stdout.print "\nWould you like to bypass the stripe payment? (no to test stripe or any key to bypass) "
    stripe_response = $stdin.gets.strip!
    unless stripe_response.downcase == 'no'
      puts "\nBypassing stripe.."
      skip_stripe!(user)
    end

    $stdout.print "\nWould you like to generate a complete profile for this organisation? (no to skip this step or any key to continue) "
    self_assessment_response = $stdin.gets.strip!
    unless self_assessment_response.downcase == 'no'
      puts "\nGenerating profile.."
      complete_organisation_profile(organisation, assessment)
    end

    $stdout.print "\nWould you like to generate a complete self-assessment for this organisation? (no to skip this step or any key to continue) "
    self_assessment_response = $stdin.gets.strip!
    unless self_assessment_response.downcase == 'no'
      puts "\nGenerating self assessment.."
      complete_self_assessment(assessment)
    end
  end

  desc "Push a user passed the stripe payment step."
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

  desc "Complete an organisation's profile"
  task :complete_organisation_profile => :environment do
    $stdout.print "Enter email: "
    email = $stdin.gets
    email.strip!

    user = User.find_by(email: email)
    abort "Could not find user with that email" unless user.present?

    organisation = user.owner_of
    abort "Could not find organisation for this user" unless organisation.present?

    assessment = organisation.assessments.last
    abort "Could not find assessment for this user" unless assessment.present?

    complete_organisation_profile(organisation, assessment)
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
def complete_organisation_profile(organisation, assessment)
  organisation.locations.create!(name: 'London')
  organisation.locations.create!(name: 'Berlin')
  puts "\nCreated locations in London and Berlin"

  organisation.departments.create!(name: 'Marketing')
  organisation.departments.create!(name: 'Sales')
  puts "Created Sales and Marketing departments"

  assessment.transition_to! :self_assessment_launched

  if organisation.organisation_type == 'business'
    organisation.update(
      industry: 'Banking',
      reason_for_signup: 'Lorem ipsum'
    )
  else
    organisation.update(
      reason_for_signup: 'Lorem ipsum',
      urn: '1234',
      educational_setting_type: 'Primary',
      website: 'www.example.com',
      cluster_chain_or_mat: 'Lorem ipsum',
      student_body_makeup: 'mixed_sex'
    )
  end

  assessment.update(
    gender_pay_gap: '2',
    equal_leadership: '1',
    equal_management: '1'
  )

  puts "\nOrganisation profile updated."
end

def complete_self_assessment(assessment)
  submission = assessment.submissions.where(result_type: 'SelfAssessment')
  questions = submission.first_incomplete_section.questions
  # split by response_type
  # generate random answers for each question in each response_type
  # random_progress_answer # does this method work?
  # save
end

# option to stop the task early
# prints list of other individual tasks that might be useful
def stop_here?
  $stdout.print "\nWould you like to continue with more setup or start testing from here? (quit to leave or any other key to continue) "
  should_quit = $stdin.gets.strip!

  if should_quit.downcase == 'quit'
    puts "\nMore tasks: "
    puts "rake user:skip_stripe"
    puts "rake user:complete_organisation_profile"
    return true
  end

  return false
end

def random_progress_answer
  key = ProgressValue.chosen_options.keys.sample
  value = ProgressValue.chosen_options[key]
  value
end
