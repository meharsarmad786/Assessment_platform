# Represents the resources that we store in Dato CMS. They consist of text,
# images, videos, quotes, etc. They're available to paid members once they've
# completed their first self-assessment, and we also recommend resources for
# specific questions of the assessment.
class Resource
  CACHE_EXPIRY = Rails.env.test? ? 48.hours : 1.hour
  MAX_PER_REQUEST = 100

  class Set < Array
    def find_with_id(id)
      find_in_array { |x| x.id == id }
    end

    # Whittle resources down to just ones for this question. A little domain
    # specific, but it reads nice in the view.
    def for_question(question)
      question.resource_ids.map { |id| find_with_id(id) }.compact
    end

    # Override the inbuilt find method with #find_with_id. This allows us to
    # search over an array of resources using the id, instead of having to
    # fetch from Dato each time.
    alias_method :find_in_array, :find
    alias_method :find, :find_with_id
  end

  # Fetch the resources data from Dato CMS.
  def self.all(resource_type)
    filter = <<~GRAPHQL
      resourceType: {eq: "#{resource_type}"}
    GRAPHQL

    resources(filter)
  end

  # Unfurl pagination
  def self.resources(filter)
    offset = 0
    results = Resource::Set.new

    loop do
      data = resources_page(filter, offset)
      offset += data.resources.length
      results.concat(data.resources)
      # If we didn't get a full page of results, stop.
      break if data.resources.length < MAX_PER_REQUEST
    end

    results
  end

  def self.resources_page(filters, offset = 0)
    puts filters, offset
    query <<~GRAPHQL
      {
        resources: allResources(
          filter: {
            #{filters}
          },
          first: "100",
          skip: #{offset}
        ) #{content_query_snippet}
      }
    GRAPHQL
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

  def self.category(id)
    data = query <<~GRAPHQL
      {
        category(filter: {id: {eq: #{id}}}) {
          name
          id
        }
      }
    GRAPHQL

    data.category
  end

  def self.categories
    data = query <<~GRAPHQL
      {
        categories: allCategories(first: "100") {
          name
          id
        }
      }
    GRAPHQL

    data.categories
  end

  def self.category_resources(resource_type, category_id)
    filter = <<~GRAPHQL
      resourceType: {eq: "#{resource_type}"},
      category: {anyIn: [#{category_id}]}
    GRAPHQL

    resources(filter)
  end

  # DatoCMS doesnt allow you to get all resources within its parent category. This method
  # creates the data structre needed
  def self.organised_categories(categories, resources)
    category_list = []

    categories.each do |ca|
      obj = { name: ca.name, id: ca.id, data: [] }
      category_list << obj
    end

    resources.each do |resource|
      resource.category.each do |category|
        cat = category_list.find { |single_category| single_category[:name] == category.name }
        cat[:data] << resource
      end
    end

    category_list.select { |category| category[:data].present? }
  end

  def self.query(query)
    # Generate a suitable cache key; we're not doing key-based expiry so the
    # same query always gives the same cache key. Make sure you're expiring
    # the cache otherwise edits in DatoCMS will never appear.
    cache_key = Digest::MD5.hexdigest(query)

    # Cache a raw GraphQL response for this particular query.
    # result = Rails.cache.fetch(cache_key, force: true) do # this is here incase you need to force the cache to expire
    result = Rails.cache.fetch(cache_key, expires_in: CACHE_EXPIRY) do
      # Log something so we can spot cache misses.
      puts "[DATOCMS] Query #{query.gsub("\n", " ")}" unless Rails.env.test?

      response = $datocms.query(query)

      # Very crude error handling for now to avoid having to rehydrate these.
      # We never properly handled them anyway
      raise if response.errors.any?

      response.to_h
    end

    # Re-hydrate cached result. I basically peeled apart the end of the
    # graphlient `#query` method, with a bit of guessing.
    # <https://github.com/github/graphql-client/blob/master/lib/graphql/client.rb#L357>

    # First, create the object definition. This is why we couldn't just cache
    # the result from #query, because these are anonymous classes.
    definition = $datocms.parse query

    # Pull out the data, and extensions. Probably don't care about extensions
    # anyway. Note that I've skipped any kind of re-hydrating of errors, on
    # the assumption that it'd be weird if we cached an error response.
    data, extensions = result.values_at('data', 'extensions')

    # Create a response object just like #query does.
    GraphQL::Client::Response.new(
      result,
      data: definition.new(data),
      errors: nil,
      extensions: extensions
    ).data
  end

  def self.content_query_snippet
    <<~GRAPHQL
      {
        id
        title
        backgroundColour
        titleColour
        thumbnailIntro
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
        category {
          name
          id
        }
        thumbnailImage {
          url
          responsiveImage {
            srcSet
          }
        }
        mediaType {
          name
          backgroundColour
        }
      }
    GRAPHQL
  end
end
