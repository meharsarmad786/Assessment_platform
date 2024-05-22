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
        { success: false, message: "Sync unsuccessful : #{map_error_message(response.code)}" }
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
        local_authority_code: response['data']['la_code'],
      }
    end

    # User friendly error messages
    def map_error_message(response_code)
      case response_code
      when 400
        'Bad Request - Something was wrong with the request. Make sure you have to correct Wonde ID or contact your administrator.'
      when 401
        'Unauthorized - API key is invalid. Contact your administrator.'
      when 403
        'Forbidden - You do not have the correct permissions to view this school.'
      when 404
        'Not Found - The school could not be found. Make sure you have the correct Wonde ID.'
      when 422
        'Unprocessable Entity - Invalid data has been supplied, Make sure you have the correct Wonde ID or contact your admninistrator.'
      when 429
        'Too many requests. Try again later.'
      when 500
        'Internal Server Error - We had a problem with our server. Try again later.'
      when 503
        "Service Unavailable - We're temporarily offline for maintenance. Please try again later."
      end
    end
  end
end
