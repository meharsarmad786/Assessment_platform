# Represents the resources that we store in Dato CMS. They consist of text,
# images, videos, quotes, etc. They're available to paid members once they've
# completed their first self-assessment, and we also recommend resources for
# specific questions of the assessment.
class Resource

  class Set < Array
    def find_with_id(id)
      find_in_array{|x| x.id == id}
    end

    # Whittle resources down to just ones for this question. A little domain
    # specific, but it reads nice in the view.
    def for_question(question)
      question.resource_ids.map{|id| find_with_id(id)}.compact
    end

    # Override the inbuilt find method with #find_with_id. This allows us to
    # search over an array of resources using the id, instead of having to
    # fetch from Dato each time.
    alias_method :find_in_array, :find
    alias_method :find, :find_with_id
  end

  # Fetch the resources data from Dato CMS. Get the first 100 records - this
  # is to override Dato's default of 20 items, and should be ample in case GEC
  # want to add more resources. At some point, we might want to add pagination.
  def self.all(resource_type)
    data = query <<~GRAPHQL
      {
        resources: allResources(
          filter: {
            resourceType: {eq: "#{resource_type}"}
          },
          first: "100"
        ) #{content_query_snippet}
      }
    GRAPHQL

    Set.new data.resources
  end

  # Fetches the resources to show on the dashboard. Resources to show there are
  # marked with a flag in Dato, and we also limit the number here to 5 for
  # display reasons.
  def self.sample(resource_type)
    data = query <<~GRAPHQL
      {
        resources: allResources(
          filter: {
            resourceType: {eq: "#{resource_type.capitalize}"},
            showOnDashboard: {eq: "true"}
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
