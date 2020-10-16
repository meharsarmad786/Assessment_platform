# Responsible for ensuring the correct users can download the correct marks
# based on their assessment outcomes.
#
class DownloadsController < ApplicationController
  before_action :authenticate_user!

  def official_member
    check_assessment and return
    download 'official_member.zip'
  end

  def pass
    check_assessment assessment.is_pass? and return
    download 'pass.zip'
  end

  def merit
    check_assessment assessment.is_merit? and return
    download 'merit.zip'
  end

  def distinction
    check_assessment assessment.is_distinction? and return
    download 'distinction.zip'
  end

  private

  def assessment
    @assessment ||= current_user.owner_of.assessments.find params[:id]
  end

  def download(file_name)
    send_file(
      Rails.root.join('app', 'assets', 'downloads', file_name),
      type: 'application/zip'
    )
  end

  def check_assessment(condition = true)
    redirect_back fallback_location: root_path unless assessment && condition
  end
end
