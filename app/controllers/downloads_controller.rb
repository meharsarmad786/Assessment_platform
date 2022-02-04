# Responsible for ensuring the correct users can download the correct marks
# based on their assessment outcomes.
#
class DownloadsController < ApplicationController
  before_action :authenticate_user!

  def official_member
    check_assessment and return
    download 'official_member.zip'
  end

  def bronze_mover
    check_assessment assessment.bronze_mover? and return
    download 'bronze_mover.png'
  end

  def silver_shaker
    check_assessment assessment.silver_shaker? and return
    download 'silver_shaker.png'
  end

  def gold_groundbreaker
    check_assessment assessment.gold_groundbreaker? and return
    download 'gold_groundbreaker.png'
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
