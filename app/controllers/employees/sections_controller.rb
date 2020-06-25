class Employees::SectionsController < ApplicationController
  layout 'assessments'

  def show
    @sections = Section.where(survey: :employee).includes(:questions)
    @current_section = @sections.first
  end
end
