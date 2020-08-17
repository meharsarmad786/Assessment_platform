# This Controller allows users to add locations associated with their organisation.
class LocationsController < ApplicationController
  layout 'application'
  before_action :authenticate_user!
  before_action :find_organisation
  before_action :find_assessment
  before_action :ensure_application_is_paid

  def new
    @locations = @organisation.locations
  end

  def edit
    @locations = @organisation.locations
    render :new
  end

  # This bulk_modify method is a bulk create, update and delete method.
  def bulk_modify
    ActiveRecord::Base.transaction do
      @organisation.save!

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
          @organisation.locations.new(name: name)
        end
        render :new
        return
      end

      @locations = locations.map do |name|
        @organisation.locations.find_or_create_by(name: name)
      end
      @organisation.locations = @locations
    end

    if @organisation.has_departments
      redirect_to new_department_path
    else
      redirect_to new_assessment_representative_path(@organisation.assessments.last)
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
