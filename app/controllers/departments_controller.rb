# This Controller allows users to add departments associated with their organisation.
class DepartmentsController < ApplicationController
  layout 'application'
  before_action :authenticate_user!
  before_action :find_or_initialize_organisation
  before_action :find_assessment
  before_action :ensure_assessment_is_paid!

  def new
    @departments = @assessment.departments
  end

  def edit
    @departments = @assessment.departments
    render :new
  end

  # This bulk_modify method is a bulk create, update and delete method.
  #
  # See LocationsController for similar behaviour, and thus some helpful
  # understanding of how this works.
  def bulk_modify
    ActiveRecord::Base.transaction do
      @assessment.departments.destroy_all

      # Extract the department names from the params and filter away the empty strings
      @departments = department_params['departments']
        &.values
        &.reject { |p| p['name'].blank? }
        &.map { |p| @assessment.departments.new p }

      if @departments.nil? || @departments.empty?
        flash[:alert] = "You wanted to view the results by department, but you haven't added any departments here."
        redirect_to new_department_url
        raise ActiveRecord::Rollback
      end

      @departments.each(&:validate)

      # All the department names must be unique
      names = @departments.pluck(:name)
      unless names.length == names.uniq.length
        flash.now[:alert] = "You've provided multiple departments with the same name."
        render :new
        raise ActiveRecord::Rollback
      end

      @departments.each(&:save!)

      @assessment.departments = @departments
    end

    return if performed?

    if @assessment.organisation.has_locations?
      redirect_to new_assessment_representative_path(@assessment)
    else
      redirect_to assessment_path(@assessment)
    end
  rescue StandardError => e
    flash[:alert] = e.message
    redirect_to new_department_url
  end

  private

  def find_or_initialize_organisation
    @organisation = current_user.owner_of || current_user.build_owner_of
  end

  def find_assessment
    @assessment = @organisation.current_assessment
  end

  def department_params
    params.permit(departments: [:name])
  end
end
