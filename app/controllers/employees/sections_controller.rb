class Employees::SectionsController < ApplicationController
  layout 'assessments'

  def show
    @sections = Section.where(survey: :employee)
    @current_section = Section.first
  end
end
