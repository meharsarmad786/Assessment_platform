class Resource

  # Fetch the resources data from Dato CMS.
  def self.all(resource_type)
    data = query <<~GRAPHQL
      {
        resources: allResources(
          filter: {
            resourceType: {eq: "#{resource_type.capitalize}"}
          }
        ) #{content_query_snippet}
      }
    GRAPHQL

    data.resources
  end

  # Fetches a sample of 5 resources. This is useful for the dashboard, where we
  # show just a small number of resources.
  def self.sample(resource_type)
    data = query <<~GRAPHQL
      {
        resources: allResources(
          filter: {
            resourceType: {eq: "#{resource_type.capitalize}"}
          },
          first: "5"
        ) #{content_query_snippet}
      }
    GRAPHQL

    data.resources
  end

  # Fetch a resource by its Dato model ID, which is a string. We get this when
  # we query all the resources.
  def self.fetch_by_id(id)
    data = query <<~GRAPHQL
      {
        resource: resource(filter: { id: { eq: #{id}}}) #{content_query_snippet}
      }
    GRAPHQL

    data.resource
  end

  private
  
  def self.query(query)
    $datocms.query(query).data
  end

  def self.content_query_snippet
    <<~GRAPHQL
      {
        id
        title
        backgroundColour
        titleColour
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
    GRAPHQL
  end
end
