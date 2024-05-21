require 'httparty'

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

    def call
      response = self.class.get("/schools/#{@params[:wonde_id]}", @options)
      parse_response(response)
    end

    private

    def parse_response(response)
      case response.code
      when 200, 201
        update_organisation_with_wonde_data(response)
        { success: true }
      else
        { success: false, error: "Error: #{response.code} - #{response.body}" }
      end
    end

    def update_organisation_with_wonde_data(response)
      @organisation.update(wonde_hash(response))
    end

    def wonde_hash(response)
      {
        wonde_id: @params[:wonde_id],
        wonde_enabled: @params[:wonde_enabled],
        postcode: response['data']['address']['address_postcode'],
      }
    end
  end
end
