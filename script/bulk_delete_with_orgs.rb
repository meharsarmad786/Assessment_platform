#!/usr/bin/env ruby
# Usage: rails runner script/bulk_delete_with_orgs.rb [email_list_file] [options]
# Options:
#   --dry-run, -d     Preview deletion without executing
#   --force, -f       Skip confirmation prompts
#   --help, -h        Show help
#
# This script uses the same logic as delete_account.rb but processes multiple accounts.
# It properly handles organisation deletion with all associated data.

require 'optparse'
require_relative 'delete_account'

class BulkAccountDeletionWithOrgs
  attr_reader :email_list, :options, :logger

  def initialize(email_list, options = {})
    @email_list = email_list
    @options = options
    @logger = Logger.new(options[:log_file] || STDOUT)
    
    if @options[:dry_run]
      @logger.info "==== DRY RUN MODE ====".center(80)
      @logger.info "No changes will be saved to the database".center(80)
      @logger.info "======================".center(80)
      @logger.info ""
    end
  end

  def perform
    @logger.info "Starting bulk deletion for #{email_list.size} accounts"
    @logger.info "This will use the proper GEC deletion process for each account"
    @logger.info ""

    results = {
      successful: [],
      failed: [],
      cancelled: []
    }

    email_list.each_with_index do |email, index|
      @logger.info "[#{index + 1}/#{email_list.size}] Processing: #{email}"
      @logger.info "=" * 50
      
      # Use the existing AccountDeletion class for each email
      deleter = AccountDeletion.new(email.strip, @options)
      
      begin
        success = deleter.perform
        
        if success
          @logger.info "✅ Successfully processed: #{email}"
          results[:successful] << email
        else
          @logger.warn "❌ Failed or cancelled: #{email}"
          results[:failed] << email
        end
      rescue => e
        @logger.error "💥 Error processing #{email}: #{e.message}"
        results[:failed] << email
      end
      
      @logger.info ""
      @logger.info ""
    end

    # Summary
    @logger.info "=" * 60
    @logger.info "FINAL SUMMARY".center(60)
    @logger.info "=" * 60
    @logger.info "Total processed: #{email_list.size}"
    @logger.info "Successfully deleted: #{results[:successful].size}"
    @logger.info "Failed/cancelled: #{results[:failed].size}"
    @logger.info ""

    if results[:successful].any?
      @logger.info "✅ Successfully deleted:"
      results[:successful].each do |email|
        @logger.info "   #{email}"
      end
      @logger.info ""
    end

    if results[:failed].any?
      @logger.info "❌ Failed or cancelled:"
      results[:failed].each do |email|
        @logger.info "   #{email}"
      end
      @logger.info ""
    end

    return results
  end
end

# Main execution
if __FILE__ == $0
  options = {}
  
  parser = OptionParser.new do |opts|
    opts.banner = "Usage: rails runner script/bulk_delete_with_orgs.rb [email_list_file] [options]"
    opts.separator ""
    opts.separator "This script uses the proper GEC deletion process (same as delete_account.rb)"
    opts.separator "for each account, which includes deleting entire organisations and associated data."
    opts.separator ""
    
    opts.on("-d", "--dry-run", "Preview deletion without executing") do
      options[:dry_run] = true
    end
    
    opts.on("-f", "--force", "Skip confirmation prompts") do
      options[:force] = true
    end
    
    opts.on("-h", "--help", "Show this help message") do
      puts opts
      exit
    end
  end
  
  parser.parse!(ARGV)
  
  if ARGV.size < 1
    puts parser
    exit 1
  end
  
  email_file = ARGV[0]
  
  unless File.exist?(email_file)
    puts "Error: File #{email_file} not found"
    exit 1
  end
  
  emails = File.readlines(email_file).map(&:strip).reject(&:empty?)
  
  if emails.empty?
    puts "Error: No emails found in #{email_file}"
    exit 1
  end
  
  puts "⚠️  WARNING: This will delete entire organisations and all associated data!"
  puts "   Accounts to process: #{emails.size}"
  puts ""
  
  unless options[:force] || options[:dry_run]
    print "Are you sure you want to continue? (type 'yes' to confirm): "
    response = STDIN.gets.chomp.downcase
    unless response == 'yes'
      puts "Operation cancelled."
      exit 0
    end
  end
  
  deleter = BulkAccountDeletionWithOrgs.new(emails, options)
  results = deleter.perform
  
  # Exit with error code if any deletions failed
  exit(results[:failed].any? ? 1 : 0)
end 