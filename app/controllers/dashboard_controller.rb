class DashboardController < ApplicationController

  def show
    if current_user
      @self_assessment = current_user.self_assessments.where.not(submitted_at: nil)
    end
    @sections = Section.representative.order(number: :asc)
  end
end
