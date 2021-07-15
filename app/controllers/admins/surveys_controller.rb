class Admins::SurveysController < Admins::BaseController
  before_action :authenticate_admin!
  before_action :authenticate_with_otp!

  layout "admins"

  # GET admin/surveys or admin/surveys.json
  def index
    @surveys = Survey.all.order(created_at: :desc)
  end

end
