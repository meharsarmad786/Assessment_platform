require 'httparty'

# Service to sync the organisation with Wonde and retrieve the postcode.
# It is used in the Admins::OrganisationsController.
# Makes a call using HTTParty to the Wonde API. Retrieves the postcode and updates the organisation.
module Utilities
  class SyncWithWonde
    include HTTParty
    base_uri 'https://api.wonde.com/v1.0'

    def initialize(params, organisation)
      @params = params
      @organisation = organisation
      @options = {
        headers: {
          'Authorization' => "Bearer #{ENV["WONDE_TOKEN"]}",
          'Content-Type' => 'application/json'
        }
      }
    end

    # GET /schools/:wonde_id
    # returns a Hash{} from #parse_response
    #         :success - Boolean
    #         :message - String describing the result
    def call
      response = self.class.get("/schools/#{params[:wonde_id]}", options)
      parse_response(response)
    end

    private

    attr_reader :params, :organisation, :options

    def parse_response(response)
      case response.code
      when 200, 201
        update_organisation_with_wonde_data!(response)
        { success: true, message: 'Organisation was successfully synced with Wonde.' }
      else
        Rails.logger.error "Error: #{response.code} - #{response.body}"
        { success: false, message: "Error: #{response.code} - #{response.body}" }
      end
    end

    def update_organisation_with_wonde_data!(response)
      organisation.update!(wonde_hash(response))
    end

    def wonde_hash(response)
      {
        wonde_id: params[:wonde_id],
        wonde_enabled: params[:wonde_enabled],
        postcode: response['data']['address']['address_postcode'],
      }
    end
  end
end
