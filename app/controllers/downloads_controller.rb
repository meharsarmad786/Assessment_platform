# Responsible for ensuring the correct users can download the correct marks
# based on their assessment outcomes.
#
class DownloadsController < ApplicationController
  before_action :authenticate_user!

  def official_member
    check_assessment and return
    MixpanelTracker.track_download_mark(current_user, 'Member', request.remote_ip) unless current_admin
    download_with_custom_name 'official-member.png', 'Champion_Badge'
  end

  def bronze
    check_assessment assessment.bronze? and return
    MixpanelTracker.track_download_mark(current_user, 'Bronze', request.remote_ip) unless current_admin
    download_with_custom_name 'bronze-mover.png', 'Champion_Award_Bronze'
  end

  def silver
    check_assessment assessment.silver? and return
    MixpanelTracker.track_download_mark(current_user, 'Silver', request.remote_ip) unless current_admin
    download_with_custom_name 'silver-shaker.png', 'Champion_Award_Silver'
  end

  def gold
    check_assessment assessment.gold? and return
    MixpanelTracker.track_download_mark(current_user, 'Gold', request.remote_ip) unless current_admin
    download_with_custom_name 'gold-groundbreaker.png', 'Champion_Award_Gold'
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

  def download_with_custom_name(file_name, base_name)
    org_name = assessment.organisation.name.gsub(/[^A-Za-z0-9]/, '_')
    date_str = Date.current.strftime('%Y-%m-%d')
    custom_filename = "#{base_name}_#{org_name}_#{date_str}.png"
    
    send_file(
      Rails.root.join('app', 'assets', 'downloads', file_name),
      type: 'application/png',
      filename: custom_filename
    )
  end

  def check_assessment(condition = true)
    redirect_back fallback_location: root_path unless assessment && condition
  end
end
