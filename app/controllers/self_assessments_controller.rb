class SelfAssessmentsController < ApplicationController
  before_action :authenticate_user!

  def new; end

  def create
    self_assessment = current_user.create_self_assessment()
    redirect_to self_assessment_section_path(Section.first, self_assessment)
  end
end
