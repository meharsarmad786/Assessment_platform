module Utilities
  class RemoveBusinessData
    def initialize; end

    def self.call
      puts 'Starting'

      puts 'Removing business surveys'
      Survey.where(organisation_type: 0).destroy_all
      puts 'Business surveys deleted'

      puts 'Gathering all business organisations'
      organisations = Organisation.where(organisation_type: 0)

      puts 'Deleting business users'
      organisations.each do |organisation|
        organisation.users.destroy_all
      end

      organisations.destroy_all
      puts 'Deleting business organisations'

      puts 'Done'
    end
  end
end
