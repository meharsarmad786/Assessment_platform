require 'io/console'

namespace :setup do
  desc "Create an admin who will be able to impersonate users"
  task :create_admin => :environment do

    $stdout.print "Enter email: "
    email = $stdin.gets
    email.strip!

    $stdout.print "Enter password: "
    password = $stdin.noecho(&:gets)
    password.strip!

    Admin.create!(email: email, password: password)

    $stdout.puts "\nAn admin account for #{email} has been created."
  end
end
