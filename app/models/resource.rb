class Resource

  # Fetch the resources data from Dato CMS.
  def self.all
    data = query <<~GRAPHQL
      {
        resources: allResourceNews {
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
              _modelApiKey
              sectionNumber
              heading
            }
            ... on VideoRecord {
              _modelApiKey
              caption
              video {
                title
                url
              }
            }
            ... on ImageRecord {
              _modelApiKey
              caption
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
