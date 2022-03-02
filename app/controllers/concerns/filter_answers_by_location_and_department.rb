# Re-usable methods that can be composed into a controller that loads
# aggregated answers and then needs to filter them somehow.
#
# TODO: I feel like there's a better abstraction somewhere. Instead of
# overriding the entire of load_aggregated_answers we could just override the
# initial fetch (e.g. fetch all for section, fetch for one question, etc) and
# then it could all share a base controller that does the filtering.
#
# It's close!
module FilterAnswersByLocationAndDepartment
  extend ActiveSupport::Concern

  def filter_by_location!
    if current_user.non_owner_rep?
      @aggregated_answers = @aggregated_answers
        .where(location_id: current_user.representative_for)
      return
    end

    if params[:location].present?
      @aggregated_answers = @aggregated_answers
        .where(
          location_id: params[:location]
        )
    end
  end

  def filter_by_department!
    if params[:department].present?
      @aggregated_answers = @aggregated_answers
        .where(
          department_id: params[:department]
        )
    end
  end
end
