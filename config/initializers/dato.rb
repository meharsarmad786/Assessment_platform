$datocms = Graphlient::Client.new(
  'https://graphql.datocms.com/environments/master-copy-2021-10-01',
  headers: {
    'Authorization' => "Bearer #{Rails.application.credentials.dato_read_api_token}"
  }
)
