class Resource

  # Fetch the resources data from Dato CMS.
  def self.all
    data = query <<~GRAPHQL
      {
        resources: allResourceNews #{resource_content}
      }
    GRAPHQL

    data.resources
  end

  def self.fetch_by_id(id)
    data = query <<~GRAPHQL
      {
        resource: resourceNew(filter: { id: { eq: #{id}}}) #{resource_content}
      }
    GRAPHQL

    data.resource
  end

  private
  
  def self.query(query)
    $datocms.query(query).data
  end

  def self.resource_content
    <<~GRAPHQL
      {
        id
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
    GRAPHQL
  end
end
