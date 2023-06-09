module HasSurveyResults
  extend ActiveSupport::Concern

  def find_survey_type!
    if SurveyResult.valid_types.include?(params[:survey_type])
      # to_sym to align with enums and AggAns scopes
      @survey_type = params[:survey_type].to_sym
    else
      redirect_to root_path, alert: 'Invalid survey type'
    end
  end

  def find_survey_result!(assessment, survey_type)
    @survey_result = SurveyResult.new(assessment, survey_type)
  end
end
