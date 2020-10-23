# This Controller allows users to add departments associated with their organisation.
class DepartmentsController < ApplicationController
  layout 'application'
  before_action :authenticate_user!
  before_action :find_or_initialize_organisation
  before_action :find_assessment
  before_action :ensure_assessment_is_paid!

  def new
    @departments = @organisation.departments
  end

  def edit
    @departments = @organisation.departments
    render :new
  end

  # This bulk_modify method is a bulk create, update and delete method.
  def bulk_modify
    ActiveRecord::Base.transaction do
      @organisation.save!

      # Extract the department names from the params and filter away the empty strings
      departments = (params["departments"]&.values || []).filter(&:present?)
      if departments.empty?
        flash[:alert] = "You wanted to view the results by department, but you haven't added any departments here."
        redirect_to new_department_url
        return
      end

      # All the department names must be unique
      unless departments.uniq.length == departments.length
        flash.now[:alert] = "You've provided multiple departments with the same name."
        @departments = departments.map do |name|
          @organisation.departments.new(name: name)
        end
        render :new
        return
      end

      @departments = departments.map do |name|
        @organisation.departments.find_or_create_by(name: name)
      end
      @organisation.departments = @departments
    end

    if @organisation.has_locations
      redirect_to new_assessment_representative_path(@organisation.assessments.last)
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
    params.permit(departments: {})
  end
end
