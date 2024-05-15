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
__END__
{
  "data": {
    "id": "A1930499544",
    "name": "Wonde Testing School",
    "establishment_number": "10000",
    "urn":10003,
    "phase_of_education": "SECONDARY",
    "la_code": "10000",
    "timezone": "Europe\/London",
    "mis": "SIMS",
    "address": {
      "address_line_1": "Address Line 1",
      "address_line_2": "Address Line 2",
      "address_town": "Address Town",
      "address_postcode": "CB8 7SG",
      "address_country": {
        "code": "GBR",
        "name": "England"
      }
    },
    "extended": {
      "allows_writeback": true,
      "has_timetables": true,
      "has_lesson_attendance": true,
      "audit_approved_at": {
        "date": "2022-04-06 10:42:46",
        "timezone_type": 3,
        "timezone": "UTC"
      }
    },
    "region":{
      "code": "GBR",
      "domain": "api.wonde.com",
      "school_url": "https:\/\/api.wonde.com\/v1.0\/schools\/A1930499544",
      "identifiers": {
        "la_code": "10000",
        "establishment_number": "10000",
        "urn": 10003
      }
    }
  },
  "meta": {
    "includes": ["cbds"]
  }
}%


{
  "error": "resource_not_found",
  "error_description": "Resource not found"
}%