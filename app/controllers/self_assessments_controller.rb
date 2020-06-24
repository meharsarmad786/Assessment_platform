class SelfAssessmentsController < ApplicationController
  before_action :authenticate_user!

  def new; end

  def create
    self_assessment = current_user.self_assessments.create
    first_section_number = Section.first.number
    redirect_to self_assessment_section_path(self_assessment, first_section_number)
  end
end
