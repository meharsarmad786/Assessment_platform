require 'csv'

namespace :setup do
  desc "Load all the questions into the DB. Specify the file with ENV[FILE_PATH]."
  task :import_questions => :environment do
    if ENV["CLEAN"]
      warn "Removing existing sections if you press enter..."
      STDIN.gets
      Section.destroy_all
    end

    if ENV['FILE_PATH'].present?
      file = Rails.root.join ENV['FILE_PATH']

      unless File.exists?(file)
        throw "#{file_path} not found. Supply an alternative FILE_PATH"
      end

      QuestionImporter.new(file).import!
    else
      if ENV["USE_LIVE_QUESTIONS"]
        base_path = "db/seeds/live"
      else
        base_path = "db/seeds"
      end

      %w(school-employee-questions.csv
        school-representative-questions.csv
        business-employee-questions.csv
        business-representative-questions.csv).each do |file|

        path = Rails.root.join base_path, file

        puts "\nImporting #{path}..."

        QuestionImporter.new(path).import!
      end
    end
  end

  desc "Create Assessment Surveys"
  task :surveys => :environment do
    # should be active survey when we have them
    rep_business = Survey.find_by(name: '2020 Business SA')
    emp_business = Survey.find_by(name: '2020 Business EA')
    rep_edu = Survey.find_by(name: '2020 Education SA')
    emp_edu = Survey.find_by(name: '2020 Education EA')
    Assessment.all.each do |assessment|
      org = Organisation.find_by(id: assessment.organisation_id)

      if org.present? && org.organisation_type == "business"
        AssessmentSurvey.create!(survey: rep_business, assessment: assessment, respondent_type: rep_business.respondent_type)
        AssessmentSurvey.create!(survey: emp_business, assessment: assessment, respondent_type: emp_business.respondent_type)
        puts "created business assessment surveys\n"
      elsif org.present? && org.organisation_type == "school"
        AssessmentSurvey.create!(survey: rep_edu, assessment: assessment, respondent_type: rep_edu.respondent_type)
        AssessmentSurvey.create!(survey: emp_edu, assessment: assessment, respondent_type: emp_edu.respondent_type)
        puts "created school assessment surveys\n"
      end
    end
  end
end
