# Responsible for handling survey sections within Employee Assessments.
class EmployeeAssessments::SectionsController < ApplicationController
  layout 'assessments'

  before_action :authenticate_employee!

  def show
    @employee_assessment = current_employee.employee_assessments.find params[:employee_assessment_id]
    @sections = Section.employee

    @current_section = @sections.find_by!(number: params[:number])

    @questions = @current_section.questions.select <<~SQL.squish
      id, title, number,
      (
        SELECT
          chosen_option
        FROM answers
        JOIN likert_values ON answers.answer_value_id = likert_values.id
        WHERE
          question_id = questions.id AND
          submission_id = #{@employee_assessment.submission.id}
      ) AS answer_value,
      (
        SELECT
          comment
        FROM answers
        WHERE
          question_id = questions.id AND
          submission_id = #{@employee_assessment.submission.id}
      ) AS comment
    SQL
  end
end
