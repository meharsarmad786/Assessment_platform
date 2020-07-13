module Assessments
  # Responsible for the concept of top level Assessments, which can be launched by
  # organisations to collect assessment results from their respresentatives and
  # employees, as self-assessments and employee assessments respectively.
  class FiltersController < ApplicationController
    layout 'application'
    before_action :authenticate_user!
    before_action :find_or_initialize_organisation

    def new
      @assessment = current_user.owner_of.assessments.last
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

      if params['location'] == 'yes'
        @organisation.update(has_locations: true)
        redirect_to new_location_path
      else
        @organisation.locations.destroy_all
        redirect_to assessments_filter_path(@assessment)
      end
    end

    # This `show` page corresponds to the final check page, before a user launches
    # their assessment.
    def show
      @assessment = current_user.owner_of.assessments.find params[:id]
      @locations = @organisation.locations
    end

    private

    def find_or_initialize_organisation
      @organisation = current_user.owner_of || current_user.build_owner_of
    end
  end
end
