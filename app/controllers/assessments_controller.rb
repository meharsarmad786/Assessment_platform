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

  def create
    ActiveRecord::Base.transaction do
      @organisation.save!
      @assessment = @organisation.assessments.create!
      if !@assessment.persisted? && !@organisation.persisted?
        raise ActiveRecord::Rollback
      end
    end

    if @assessment.errors.any? || @organisation.errors.any?
      render :new
      return
    end

    has_locations = params['locations'] == 'yes'
    has_departments = params['departments'] == 'yes'
    @organisation.update(
      has_locations: has_locations,
      has_departments: has_departments
    )

    # Remove unwanted locations and departments
    @organisation.locations.destroy_all unless has_locations
    @organisation.departments.destroy_all unless has_departments

    if has_locations
      redirect_to new_location_path
    elsif has_departments
      redirect_to new_department_path
    else
      redirect_to assessment_path(@assessment)
    end
  end

  # This `show` page corresponds to the final check page, before a user launches
  # their assessment.
  def show
    @assessment = current_user.owner_of.assessments.find params[:id]
    @locations = @organisation.locations
    @departments = @organisation.departments
  end

  private

  def find_or_initialize_organisation
    @organisation = current_user.owner_of || current_user.build_owner_of
  end
end
