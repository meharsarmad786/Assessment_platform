class Resource

  # Fetch the resources data from Dato CMS.
  def self.all
    data = query <<~GRAPHQL
      {
        resources: allResources {
          title
          intro
          blocks {
            heading
            quote
            quoteAttribution
            content
            boldContent
            video {
              title
              url
            }
            image {
              url
              title
              alt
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
