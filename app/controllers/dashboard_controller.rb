class DashboardController < ApplicationController

  def show
    # TODO: Once we have an Assessments table, we should remove the
    # assessment_launched column from the User table and fix this code.
    @is_assessment_launched = user_signed_in? && current_user.assessment_launched

    if user_signed_in?
      @is_self_assessment_complete = !!current_user.self_assessments[0]&.submitted_at

      current_organisation = Organisation.find_by(owner_id: current_user)
      if current_organisation
        # TODO: Once we have assessments, the "1" in the url below can be changed
        # to the Assessment Id.
        @new_magic_link_url = "#{root_url}start/1-#{current_organisation.name}"
      end
    end
  end

  # This action is a temporary fix so Employers can launch assessments before we've
  # made the Assessment db table. TODO: Delete this action once we've added an
  # Assessment table.
  def launch_assessment
    current_user.update!(assessment_launched: true)
    redirect_to root_path
  end

end
