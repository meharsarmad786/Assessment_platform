class Admins::SurveysController < ApplicationController
  layout "admins"

  # GET admin/surveys or admin/surveys.json
  def index
    @surveys = Survey.all.order(created_at: :desc)
  end

end
