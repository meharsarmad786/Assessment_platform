desc 'Reset organisation assessment'
task reset_organisation_assessment: :environment do
  org_name = ENV['ORG_NAME']
  raise 'ORG_NAME environment variable is not set' if org_name.blank?
  command = './support/bin/reset_organisation_assessment.rb'
  system("#{command} #{org_name}")
end
