$datocms = Graphlient::Client.new(
    'https://graphql.datocms.com/',
    headers: {
      "Authorization" => "Bearer #{Rails.application.credentials.dato_read_api_token}"
    }
  )

