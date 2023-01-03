# Until 2022 December this codebase was used to serve both business and education organisations.
# But now the time has come to keep them separate and the GEC is now focused on educational organisations..
# Therefore we need to remove all data related the business side.
namespace :one_off do
  desc 'upodate employee assessments to staff surveys'
  task update_employee_assessment: :environment do
    Utilities::UpdateToStaffSurveys.call
  end
end