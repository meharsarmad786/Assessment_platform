module Admins::ActiveSurveysHelper
  def option_text_and_values(active_surveys)
    active_surveys.map { |active_survey| [active_survey.name, active_survey.id] }
  end
end
