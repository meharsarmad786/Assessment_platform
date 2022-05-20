# Responsible for ensuring the correct users can download the correct marks
# based on their assessment outcomes.
#
class DownloadsController < ApplicationController
  before_action :authenticate_user!

  def official_member
    check_assessment and return
    MixpanelTracker.track_download_mark(current_user, 'Member', request.remote_ip) unless current_admin
    download 'official_member.zip'
  end

  def bronze
    check_assessment assessment.bronze? and return
    MixpanelTracker.track_download_mark(current_user, 'Bronze', request.remote_ip) unless current_admin
    download 'bronze-mover.png'
  end

  def silver
    check_assessment assessment.silver? and return
    MixpanelTracker.track_download_mark(current_user, 'Silver', request.remote_ip) unless current_admin
    download 'silver-shaker.png'
  end

  def gold
    check_assessment assessment.gold? and return
    MixpanelTracker.track_download_mark(current_user, 'Gold', request.remote_ip) unless current_admin
    download 'gold-groundbreaker.png'
  end

  private

  def assessment
    @assessment ||= current_user.owner_of.assessments.find params[:id]
  end

  def download(file_name)
    send_file(
      Rails.root.join('app', 'assets', 'downloads', file_name),
      type: 'application/png'
    )
  end

  def check_assessment(condition = true)
    redirect_back fallback_location: root_path unless assessment && condition
  end
end
