require 'open3'

desc 'Generate demographic data CSV for an organisation'
task :generate_demographics_csv do
  raise 'This task can only be run in development environment' unless Rails.env.development?

  org_id = ENV['ORG_ID']
  org_name = ENV['ORG_NAME'].gsub(/\W+/, ' ').strip # remove non-word characters
  heroku_app_name = ENV['HEROKU_APP_NAME']

  unless org_id && org_name && heroku_app_name
    raise 'Missing environment variable(s). Please set ORG_ID, ORG_NAME, and HEROKU_APP_NAME.'
  end

  # Run the Heroku rake task to generate the CSV file
  output, status = Open3.capture2e(
    "heroku run -x rails get_demographic_data ORG_ID=#{org_id} -a #{heroku_app_name}"
  )

  if status.success?
    # Remove everything preceding the first line with "Demographic," in the CSV file
    csv_output = output.sub(/\A.*?(?=Demographic,)/m, '')

    # Generate a filename for the CSV file
    filename = "#{Time.now.strftime("%Y-%m-%d")} #{org_name} Demographic Data [SENSITIVE].csv"

    # Write the CSV data to a file
    File.write(filename, csv_output)

    # Print the filename of the generated CSV file
    puts "CSV file generated: #{filename}"

    # Open the current folder in Finder
    puts 'Opening the current directory...'
    %x(open .)

    # Open the Google Drive folder if the environment variable is set
    puts 'Opening the Google Drive folder on the web...'
    if ENV['DEMOGRAPHICS_GOOGLE_DRIVE_URL'].present?
      %x(open #{ENV['DEMOGRAPHICS_GOOGLE_DRIVE_URL']})
    else
      puts 'Set the environment variable DEMOGRAPHICS_GOOGLE_DRIVE_URL for next time.'
    end
  else
    # Print the stderr output if the Heroku command failed
    STDERR.puts output

    # Raise an error with the command's exit status
    raise "Command failed with status #{status.exitstatus}"
  end
end
