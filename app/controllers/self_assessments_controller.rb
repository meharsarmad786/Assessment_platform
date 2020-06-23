class SelfAssessmentsController < ApplicationController
  before_action :authenticate_user!

  def new; end

  def create
    self_assessment = current_user.self_assessments.create
    redirect_to self_assessment_section_path(self_assessment, 1)
  end
end
