class DashboardController < ApplicationController

  def show
    @self_assessment = SelfAssessment.where.not(submitted_at: nil)
    @sections = <<~SQL.squish
      sections.id, sections.title, answers.answer_value, count(answers)
      JOIN questions on sections.id = questions.section_id
      JOIN answers on questions.id = answers.question_id
      FROM sections
      WHERE survey = 1
      GROUP BY sections.id, sections.title, answers.answer_value 
      SQL

  end
end
