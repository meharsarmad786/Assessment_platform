require 'io/console'

namespace :setup do
  desc "Create a user, organisation and assessment."
  task :initial_sign_up => :environment do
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
      puts "User created."
    else
      abort "\nCould not create user: \n#{user.errors.full_messages}"
    end

    puts "Create Organisation:"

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
      puts "Organisation created."
    else
      abort "\nCould not create Organisation: \n#{organisation.errors.full_messages}"
    end

    assessment = organisation.assessments.new(num_of_respondents: num_respondents)

    if assessment.save
      puts "Assessment created."
    else
      abort "\nCould not create Assessment: \n#{assessment.errors.full_messages}"
    end

    puts "Success :)"
  end
end
