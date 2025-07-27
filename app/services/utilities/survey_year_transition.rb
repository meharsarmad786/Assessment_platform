module Utilities
  class SurveyYearTransition
    def self.call(target_year = nil)
      new(target_year).call
    end

    def initialize(target_year = nil)
      @target_year = target_year || (Date.current.year + 1)
      @current_year = Date.current.year
    end

    def call
      ActiveRecord::Base.transaction do
        puts "Starting survey year transition to #{@target_year}/#{@target_year + 1}..."
        
        # Get all active surveys
        active_surveys = ActiveSurvey.includes(:survey).all
        
        if active_surveys.empty?
          raise "No active surveys found. Please set up active surveys first."
        end
        
        puts "Found #{active_surveys.count} active surveys to duplicate:"
        active_surveys.each do |active_survey|
          puts "  - #{active_survey.survey.name} (#{active_survey.respondent_type})"
        end
        
        # Duplicate each active survey
        new_surveys = []
        active_surveys.each do |active_survey|
          puts "\nDuplicating #{active_survey.survey.name}..."
          
          new_survey = duplicate_survey(active_survey.survey)
          new_surveys << new_survey
          
          puts "  ✓ Created: #{new_survey.name}"
        end
        
        puts "\n=== Summary ==="
        puts "Successfully duplicated #{new_surveys.count} surveys:"
        new_surveys.each do |survey|
          puts "  - #{survey.name} (ID: #{survey.id})"
        end
        
        new_surveys
      end
    end

    private

    def duplicate_survey(survey)
      # Use the existing duplication service
      new_survey = Utilities::DuplicateSurvey.call(survey.id, dry_run: false)
      
      # Update the name to reflect the new year
      clean_name = survey.name.gsub(/^\d{4}\/\d{4}\s*/, '').gsub(/^\d{4}\s*/, '')
      new_survey.update!(
        name: "#{@target_year}/#{@target_year + 1} #{clean_name}",
        draft: true
      )
      
      new_survey
    end
  end
end 