#!/usr/bin/env ruby
# Usage: rails runner script/delete_account.rb [user_email] [options]
# Options:
#   --dry-run, -d     Preview deletion without executing
#   --force, -f       Skip confirmation prompts
#   --help, -h        Show help

require 'optparse'

class AccountDeletion
  attr_reader :user_email, :options, :logger

  def initialize(user_email, options = {})
    @user_email = user_email
    @options = options
    @options[:dry_run] = ENV['DRY_RUN'] == 'true' if ENV['DRY_RUN']
    @options[:force] = ENV['FORCE'] == 'true' if ENV['FORCE']
    @logger = Logger.new(options[:log_file] || STDOUT)
    
    if @options[:dry_run]
      @logger.info "==== DRY RUN MODE ====".center(80)
      @logger.info "No changes will be saved to the database".center(80)
      @logger.info "======================".center(80)
      @logger.info ""
    end
  end

  def perform
    begin
      # Find the organization owner
      @logger.info "Looking for user with email: #{user_email}"
      organization_owner = User.find_by(email: user_email)
      
      unless organization_owner
        @logger.error "No user found with email: #{user_email}"
        return false
      end
      
      @logger.info "User found: #{organization_owner.name} (ID: #{organization_owner.id})"
      
      # Get the organization
      org = organization_owner.owner_of
      unless org
        @logger.info "User is not an organization owner"
        unless confirm("Proceed with deleting the user (not an org owner)?")
          @logger.info "Deletion cancelled"
          return false
        end
        return delete_user(organization_owner)
      end
      
      @logger.info "Organization: #{org.name} (ID: #{org.id})"
      
      # Check for representatives
      representatives = []
      if org.assessments.any?
        last_assessment = org.assessments.last
        @logger.info "Latest assessment ID: #{last_assessment.id}"
        
        if last_assessment.locations.any?
          @logger.info "Found #{last_assessment.locations.count} locations in the latest assessment"
          
          last_assessment.locations.each do |location|
            if location.representative
              representatives << {
                id: location.representative.id,
                email: location.representative.email,
                location: location.name
              }
            end
          end
          
          if representatives.any?
            @logger.info "Representatives found:"
            representatives.each do |rep|
              @logger.info "  - ID: #{rep[:id]}, Email: #{rep[:email]}, Location: #{rep[:location]}"
            end
            
            unless options[:force]
              unless confirm("Delete #{representatives.count} representatives?")
                @logger.info "Deletion cancelled"
                return false
              end
            end
            
            # Delete representatives
            unless @options[:dry_run]
              representatives.each do |rep|
                representative = User.find(rep[:id])
                @logger.info "Deleting representative: #{representative.email}"
                representative.destroy
              end
            else
              @logger.info "[DRY RUN] Would delete #{representatives.count} representatives"
            end
          else
            @logger.info "No representatives found"
          end
        else
          @logger.info "No locations found in the latest assessment"
        end
      else
        @logger.info "No assessments found for this organization"
      end
      
      # Check other users in the organization
      other_users = org.users.where.not(id: organization_owner.id)
      if other_users.any?
        @logger.info "Other users in organization:"
        other_users.each do |user|
          @logger.info "  - ID: #{user.id}, Email: #{user.email}, Name: #{user.name}"
        end
        
        unless options[:force]
          unless confirm("Delete #{other_users.count} additional users?")
            @logger.info "Deletion cancelled"
            return false
          end
        end
      else
        @logger.info "No other users in the organization"
      end
      
      # Final confirmation
      unless options[:force]
        unless confirm("Delete organization owner #{organization_owner.email} and organization #{org.name}?")
          @logger.info "Deletion cancelled"
          return false
        end
      end
      
      # Delete the owner (and associated organization)
      unless @options[:dry_run]
        @logger.info "Deleting organization owner: #{organization_owner.email}"
        organization_owner.destroy
        
        # Verify deletion
        begin
          organization_owner.reload
          @logger.error "Failed to delete user!"
          return false
        rescue => e
          @logger.info "User successfully deleted"
          return true
        end
      else
        @logger.info "[DRY RUN] Would delete organization owner: #{organization_owner.email}"
        return true
      end
      
    rescue => e
      @logger.error "Error: #{e.message}"
      @logger.error e.backtrace.join("\n")
      return false
    end
  end
  
  private
  
  def confirm(message)
    return true if options[:force]
    
    print "#{message} (yes/no): "
    response = STDIN.gets.chomp.downcase
    response == 'yes'
  end
  
  def delete_user(user)
    unless @options[:dry_run]
      @logger.info "Deleting user: #{user.email}"
      user.destroy
      
      # Verify deletion
      begin
        user.reload
        @logger.error "Failed to delete user!"
        return false
      rescue => e
        @logger.info "User successfully deleted"
        return true
      end
    else
      @logger.info "[DRY RUN] Would delete user: #{user.email}"
      return true
    end
  end
end

# Main execution
if __FILE__ == $0
  options = {}
  
  parser = OptionParser.new do |opts|
    opts.banner = "Usage: rails runner script/delete_account.rb [user_email] [options]"
    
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
  
  user_email = ARGV[0]
  
  deleter = AccountDeletion.new(user_email, options)
  success = deleter.perform
  
  exit(success ? 0 : 1)
end 