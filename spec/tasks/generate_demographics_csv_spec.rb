require 'rails_helper'
Rails.application.load_tasks

RSpec.describe 'Generating a demographics CSV' do
  let!(:org_id) { '123' }
  let!(:org_name) { 'Test Organisation' }
  let!(:heroku_app_name) { 'acme-assessment-test' }
  let!(:output_filename) { "2023-03-02 #{org_name} Demographic Data [SENSITIVE].csv" }
  let!(:expected_csv_content) do
    <<~CSV.strip
      Demographic,Answer,Count of responses
      A,5,1
      B,4,2
      C,3,3
      D,2,4
      E,1,5
    CSV
  end
  let!(:unwanted_lines) do
    <<~CSV.strip
      Unwanted Lines
      Unwanted Lines
      Unwanted Lines
      Unwanted Lines
      Unwanted Lines
    CSV
  end
  let!(:google_drive_url) { 'https://drive.google.com/drive/u/0/folders/abc123' }

  before do
    Rake::Task['generate_demographics_csv'].reenable
    travel_to Time.new(2023, 3, 2)
  end

  after { travel_back }

  describe 'entering the correct data' do
    before do
      stub_development_environment
      stub_env_parameters
    end

    context 'when DEMOGRAPHICS_GOOGLE_DRIVE_URL is not set' do
      before do
        allow(ENV).to receive(:[]).with('DEMOGRAPHICS_GOOGLE_DRIVE_URL').and_return(nil)
      end

      it 'prints a message to set the DEMOGRAPHICS_GOOGLE_DRIVE_URL environment variable' do
        expect_well_formatted_heroku_command
        expect_well_formatted_csv_write
        expect_feedback
        expect_attempt_to_open_directory_where_csv_was_written

        expect_any_instance_of(Kernel).to receive(:puts).with(
          'Set the environment variable DEMOGRAPHICS_GOOGLE_DRIVE_URL for next time.'
        )

        Rake::Task['generate_demographics_csv'].invoke
      end
    end

    context 'when DEMOGRAPHICS_GOOGLE_DRIVE_URL is set' do
      before do
        stub_development_environment
        stub_env_parameters

        allow(ENV).to receive(:[]).with('DEMOGRAPHICS_GOOGLE_DRIVE_URL').and_return(google_drive_url)
      end

      it 'opens the Google Drive folder in the browser' do
        expect_well_formatted_heroku_command
        expect_well_formatted_csv_write
        expect_feedback
        expect_attempt_to_open_directory_where_csv_was_written

        expect_any_instance_of(Kernel).to receive(:`).with("open #{google_drive_url}")

        Rake::Task['generate_demographics_csv'].invoke
      end
    end
  end

  private

  def stub_development_environment
    allow(Rails).to receive(:env).and_return(ActiveSupport::StringInquirer.new('development'))
  end

  def stub_env_parameters
    allow(ENV).to receive(:[]).with('ORG_ID').and_return(org_id)
    allow(ENV).to receive(:[]).with('ORG_NAME').and_return(org_name)
    allow(ENV).to receive(:[]).with('HEROKU_APP_NAME').and_return(heroku_app_name)
  end

  def expect_well_formatted_heroku_command
    expect(Open3).to receive(:capture2e)
      .with("heroku run -x rails get_demographic_data ORG_ID=#{org_id} -a #{heroku_app_name}")
      .and_return([
        [unwanted_lines, unwanted_lines, expected_csv_content].join("\n"),
        double(success?: true)
      ])
  end

  def expect_well_formatted_csv_write
    expect(File).to receive(:write).with(output_filename, expected_csv_content)
  end

  def expect_attempt_to_open_directory_where_csv_was_written
    expect_any_instance_of(Kernel).to receive(:`).with('open .')
  end

  def expect_feedback
    expect_any_instance_of(Kernel).to receive(:puts).with("CSV file generated: #{output_filename}")
    expect_any_instance_of(Kernel).to receive(:puts).with('Opening the current directory...')
    expect_any_instance_of(Kernel).to receive(:puts).with('Opening the Google Drive folder on the web...')
  end
end
