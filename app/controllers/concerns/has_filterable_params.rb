# Bit of a grab bag of reusable stuff for location and department
# params.
module HasFilterableParams
  extend ActiveSupport::Concern

  included do
    helper_method :filterable_params
  end

  private

  def filter_by_location!
    set_locations_and_location! unless @locations
    return unless @location

    @aggregated_answers = @aggregated_answers
      .where(location_id: @location.id)
  end

  def filter_by_department!
    set_departments_and_department! unless @departments
    return unless @department

    @aggregated_answers = @aggregated_answers
      .where(department_id: @department.id)
  end

  # Internal: Helper method to return filterable params so that dropdowns
  # can retain params e.g. filtering by department keeps any existing
  # location filter
  def filterable_params
    params.slice(:location, :department).permit!
  end

  def set_locations_and_location!
    @locations = @assessment.locations
    if current_user.owner_of.present?
      @location = @locations.find(params[:location]) if params[:location].present?
    elsif current_user.representative_for.present?
      @locations = @locations.where(representative: current_user)
      @location = if params[:location].present?
        @locations.find(params[:location])
      else
        # NOTE: We lazy load the colour bars. By adding the location to the
        # params here, all the lazy loaded colour bars are scoped to the
        # first location. Is there a better way to do this? 🤔
        params[:location] = @locations.first.id
        @locations.first
      end
    end
  end

  def set_departments_and_department!
    @departments = @assessment.departments
    @department = @departments.find(params[:department]) if params[:department].present?
  end
end
