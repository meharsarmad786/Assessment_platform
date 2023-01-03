module Utilities
  class UpdateToStaffSurveys
    def initialize; end

    def self.call
      puts 'Starting'

      puts 'Gathering all Employyee Assessments'
      employee_assessments = Submission.where(result_type: 'EmployeeAssessment')
      puts 'Changing result type to StaffSurvey'
      employee_assessments.update(result_type: 'StaffSurvey')

      puts 'Finished'
    end
  end
end
