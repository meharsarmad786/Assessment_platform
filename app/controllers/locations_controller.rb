# This Controller allows users to add locations associated with their organisation.
class LocationsController < ApplicationController
  layout 'application'
  before_action :authenticate_user!
  before_action :find_organisation
  before_action :find_assessment
  before_action :ensure_assessment_is_paid!

  def new
    @locations = @assessment.locations

    if @organisation.organisation_type == 'school'
      render 'new_school'
      return
    else
      render 'new_business'
      return
    end
  end

  def edit
    @locations = @assessment.locations

    if @organisation.organisation_type == 'school'
      render 'new_school'
      return
    else
      render 'new_business'
      return
    end
  end

  # This bulk_modify method is a bulk create, update and delete method.
  def bulk_modify
    ActiveRecord::Base.transaction do
      @assessment.save!

      # Extract the location names from the params and filter away the empty strings
      locations = (params["locations"]&.values || []).filter(&:present?)
      if locations.empty?
        flash[:alert] = "You wanted to view the results by office location, but you haven't added any locations here."
        redirect_to new_location_url
        return
      end

      # All the location names must be unique
      unless locations.uniq.length == locations.length
        flash.now[:alert] = "You've provided multiple locations with the same name."
        @locations = locations.map do |name|
          @assessment.locations.new(name: name)
        end
        if @organisation.organisation_type == 'school'
          render 'new_school'
          return
        else
          render 'new_business'
          return
        end
      end

      @locations = locations.map do |name|
        @assessment.locations.find_or_create_by(name: name)
      end
      @assessment.locations = @locations
    end

    if @assessment.organisation.has_departments?
      redirect_to new_department_path
    else
      redirect_to new_assessment_representative_path(@assessment)
    end
  rescue StandardError => e
    flash[:alert] = e.message
    redirect_to new_location_url
  end

  private

  def find_organisation
    @organisation = current_user.owner_of
  end

  def find_assessment
    @assessment = @organisation.current_assessment
  end

  def location_params
    params.permit(locations: {})
  end
end
