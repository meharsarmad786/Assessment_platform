#!/usr/bin/env ruby
# Usage: rails runner script/map_survey_questions.rb [old_survey_id] [new_survey_id] [options]
# Options:
#   --dry-run, -d   Preview mappings without saving
#   --help, -h      Show help

# Try to load better text similarity gems if available
begin
  require 'similar_text'
  puts "Using 'similar_text' gem for better similarity matching"
  USING_SIMILARITY_GEM = true
rescue LoadError
  puts "For better matching results, install the 'similar_text' gem:"
  puts "  $ bundle add similar_text"
  USING_SIMILARITY_GEM = false
end

class SurveyQuestionMapper
  attr_reader :old_survey, :new_survey, :stats, :dry_run

  def initialize(old_survey_id, new_survey_id, options = {})
    @old_survey = Survey.find(old_survey_id)
    @new_survey = Survey.find(new_survey_id)
    @stats = { mapped: 0, failed: 0, total: 0 }
    @dry_run = options[:dry_run] || false
    
    if @dry_run
      puts "==== DRY RUN MODE ====".center(80)
      puts "Changes will NOT be saved to the database".center(80)
      puts "======================".center(80)
      puts
    end
  end

  def map_questions
    puts "Mapping questions from \"#{old_survey.name}\" (ID: #{old_survey.id}) to \"#{new_survey.name}\" (ID: #{new_survey.id})"
    
    new_survey.sections.each do |new_section|
      puts "Processing section #{new_section.number}: #{new_section.title}"
      
      # Find corresponding section in old survey
      old_section = find_matching_section(new_section)
      unless old_section
        puts "  No matching section found - skipping"
        next
      end
      
      # Process all questions in this section
      new_section.questions.each do |new_question|
        @stats[:total] += 1
        # Skip questions that already have mappings
        if new_question.old_question.present?
          puts "  - Question #{new_section.number}.#{new_question.number} already mapped to #{new_question.old_question.section.number}.#{new_question.old_question.number}"
          @stats[:mapped] += 1
          next
        end
        
        map_question(new_question, old_section)
      end
    end
    
    puts "\nMapping summary:"
    puts "Total questions: #{stats[:total]}"
    puts "Successfully mapped: #{stats[:mapped]}"
    puts "Failed to map: #{stats[:failed]}"
    
    if dry_run
      puts "\n⚠️  This was a dry run - no changes were saved to the database"
      puts "To apply these changes, run without the --dry-run flag"
    end
  end
  
  private
  
  def find_matching_section(new_section)
    # Try to find by section number first
    old_section = old_survey.sections.find_by(number: new_section.number)
    
    # If not found by number, try by title similarity
    unless old_section
      best_match = nil
      best_score = 0
      
      old_survey.sections.each do |section|
        score = title_similarity(section.title, new_section.title)
        if score > best_score && score > 0.6
          best_score = score
          best_match = section
        end
      end
      
      old_section = best_match if best_match
    end
    
    if old_section
      puts "  Found matching section: #{old_section.number}: #{old_section.title}"
      if old_section.number != new_section.number
        puts "  ⚠️  Section numbers differ: #{new_section.number} → #{old_section.number}"
      end
    else
      puts "  No matching section found for: #{new_section.number}: #{new_section.title}"
    end
    
    old_section
  end
  
  def map_question(new_question, old_section)
    # Try exact position match first
    old_question = old_section.questions.find_by(number: new_question.number)
    match_method = "position"
    
    # If no match by position, try title similarity
    unless old_question
      best_match = nil
      best_score = 0
      
      old_section.questions.each do |question|
        score = title_similarity(question.title, new_question.title)
        if score > best_score && score > 0.6
          best_score = score
          best_match = question
        end
      end
      
      if best_match
        old_question = best_match
        match_method = "title similarity (#{best_score.round(2)})"
      end
    end
    
    if old_question
      if dry_run
        puts "  ✓ Would map: #{new_question.number}. #{truncate(new_question.title)}"
        puts "    → to: #{old_question.number}. #{truncate(old_question.title)} (by #{match_method})"
      else
        new_question.update(old_question: old_question)
        puts "  ✓ Mapped: #{new_question.number}. #{truncate(new_question.title)}"
        puts "    → to: #{old_question.number}. #{truncate(old_question.title)} (by #{match_method})"
      end
      @stats[:mapped] += 1
    else
      puts "  ✗ Failed to map: #{new_question.number}. #{truncate(new_question.title)}"
      @stats[:failed] += 1
    end
  end
  
  def title_similarity(title1, title2)
    return 0 if title1.blank? || title2.blank?
    
    t1 = title1.downcase.strip
    t2 = title2.downcase.strip
    
    # Use the similar_text gem if available
    if USING_SIMILARITY_GEM && t1.respond_to?(:similar)
      return t1.similar(t2) / 100.0
    end
    
    # Fall back to simple word overlap algorithm
    words1 = t1.split(/\W+/)
    words2 = t2.split(/\W+/)
    
    common_words = words1 & words2
    
    # Score based on common words percentage
    (common_words.size.to_f * 2) / (words1.size + words2.size)
  end
  
  def truncate(text, length = 60)
    text.length > length ? "#{text[0...length]}..." : text
  end
end

# Parse command line arguments
if __FILE__ == $0
  require 'optparse'
  
  options = {}
  parser = OptionParser.new do |opts|
    opts.banner = "Usage: rails runner script/map_survey_questions.rb [old_survey_id] [new_survey_id] [options]"
    
    opts.on("-d", "--dry-run", "Preview mappings without saving") do
      options[:dry_run] = true
    end
    
    opts.on("-h", "--help", "Show this help message") do
      puts opts
      exit
    end
  end
  
  # Parse the command line arguments
  parser.parse!(ARGV)
  
  if ARGV.size < 2
    puts parser
    exit 1
  end
  
  old_survey_id = ARGV[0]
  new_survey_id = ARGV[1]
  
  mapper = SurveyQuestionMapper.new(old_survey_id, new_survey_id, options)
  mapper.map_questions
end 