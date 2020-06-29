# Responsible for handling survey sections within Employee Assessments.
class Employees::SectionsController < ApplicationController
  layout 'assessments'

  before_action :authenticate_user!

  def show
    @employee_assessment = current_user.employee_assessments.find params[:employee_assessment_id]
    @sections = Section.where(survey: :employee)
    # Initialize with the first section.
    @current_section = @sections.first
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
      ) AS answer_value
    SQL

  end
end
