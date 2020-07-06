class DashboardController < ApplicationController

  def show
    if current_user
      # This is a bit temporary; eventually this should be scoped to the
      # current user's organisation
      @self_assessments = SelfAssessment.submitted
      @self_assessment_overview = SelfAssessmentOverview.new @self_assessments
      # This is super temporary, it's just a hack so that we can launch employee
      # assessments using our temporary link.
      @assessment = Assessment.first
    end
    @sections = Section.representative.order(number: :asc)

    # Fetch the resources data from Dato CMS.
    @data = query <<~GRAPHQL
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
  end

  private

  def query(query)
    datocms_client.query(query).data
  end

  def datocms_client
    Rails.application.config.datocms_client
  end
end
