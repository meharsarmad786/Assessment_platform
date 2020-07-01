# Responsible for the concept of top level Assessments, which can be launched by
# organisations to collect assessment results from their respresentatives and
# employees, as self-assessments and employee assessments respectively.
class AssessmentsController < ApplicationController
  layout 'application'
  before_action :authenticate_user!
  before_action :find_or_initialize_organisation

  def new
    @assessment = current_user.owner_of.assessments.new
  end

  private

  def find_or_initialize_organisation
    @organisation = current_user.owner_of || current_user.build_owner_of
  end
end
