class Representatives::ResultsController < ApplicationController

  def index
    # TODO: We don't have the concept of an organisation & their
    # self-assessments, so right now this is showing you _all_ self-assessments
    # in the system, as if GEC was single-tenant.
    #
    # This could _probably_ be one big fancy SQL but it's gonna be more
    # complicated than necessary, so you'll see some N+1 in the view. One day
    # we could make a SQL view or something.
    @sections = Section.
      where(survey: :representative).
      includes(:questions).
      order(:number)
  end

end
