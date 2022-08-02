# This Controller allows users to add locations associated with their organisation.
class LocationsController < ApplicationController
  layout 'application'
  before_action :authenticate_user!
  before_action :find_organisation
  before_action :find_assessment
  before_action :ensure_assessment_is_paid!

  def new
    @locations = @assessment.locations
  end

  def edit
    @locations = @assessment.locations

    render 'new'
  end

  # This bulk_modify method is a bulk create, update and delete method.
  def bulk_modify
    ActiveRecord::Base.transaction do
      @assessment.locations.destroy_all

      # location_params is a hash, not an array, so that all our fields have
      # unique IDs, which helps with tests, and if we have labels (which we
      # don't but..y'know).
      @locations = location_params['locations']
        &.values
        &.reject { |p| p['name'].blank? }
        &.map { |p| @assessment.locations.new p }

      if @locations.nil? || @locations.empty?
        # TODO: Add wording for MATs
        flash[:alert] = "You wanted to view the results by office location, but you haven't added any locations here."
        redirect_to new_location_url
        return
      end

      # All the location names must be unique
      names = @locations.pluck(:name)
      unless names.length == names.uniq.length
        flash.now[:alert] = "You've provided multiple locations with the same name."

        render 'new'
        raise ActiveRecord::Rollback
      end

      # all? shortcuts when one returns false, we want to show all errors
      @locations.each(&:validate)

      # Make sure the locations are valid (e.g. country is present)
      if @locations.any? { |l| l.errors.any? }
        flash.now[:alert] = "You've provided invalid locations."
        render 'new'
        raise ActiveRecord::Rollback
      end

      @locations.each(&:save!)

      @assessment.locations = @locations
    end

    return if performed?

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
    params.permit(locations: [:name, :country_id])
  end
end
