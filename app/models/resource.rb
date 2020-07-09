class Resource

  # Fetch the resources data from Dato CMS.
  def self.all
    data = query <<~GRAPHQL
      {
        resources: allResources {
          title
          intro
          blocks {
            ... on SectionRecord {
              _modelApiKey
              content(markdown: true)
            }
            ... on BoldSectionRecord {
              _modelApiKey
              content(markdown: true)
            }
            ... on QuoteRecord {
              _modelApiKey
              quote
              attribution
            }
            ... on SectionHeadingRecord {
              heading
              _modelApiKey
            }
            ... on VideoRecord {
              _modelApiKey
              video {
                title
                url
              }
            }
            ... on ImageRecord {
              _modelApiKey
              image {
                url
                title
                alt
              }
            }
          }
        }
      }
    GRAPHQL

    data.resources
  end

  private
  
  def self.query(query)
    $datocms.query(query).data
  end

end
