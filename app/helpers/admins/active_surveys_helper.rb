module Admins::ActiveSurveysHelper
  def id_and_names_of(active_surveys)
    active_surveys.map { |active_survey| [active_survey.name, active_survey.id] }
  end
end
