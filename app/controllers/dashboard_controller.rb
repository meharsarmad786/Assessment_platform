class DashboardController < ApplicationController

  def show
    @self_assessment = SelfAssessment.where.not(submitted_at: nil)
    @sections = Section.representative
  end
end
