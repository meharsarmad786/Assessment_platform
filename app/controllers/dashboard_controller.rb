class DashboardController < ApplicationController

  def show

    if user_signed_in?
      # TODO: Once we have an Assessments table, we should remove the
      # assessment_launched column from the User table and fix this code.
      @assessment_launched = current_user.assessment_launched
      @self_assessment_complete = current_user.self_assessments.submitted.exists?

      if current_user.owner_of.present?
        @new_magic_link_url = new_magic_link_url(current_user.owner_of)
      end
    end
  end

  # This action is a temporary fix so Employers can launch assessments before
  # we've made the Assessment db table. TODO: Delete this action once we've
  # added an Assessment table.
  def launch_assessment
    current_user.update!(assessment_launched: true)
    redirect_to root_path
  end

end
