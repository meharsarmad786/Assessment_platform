class Representatives::ResultsController < ApplicationController
  before_action :authenticate_user!

  def index
    # TODO: We don't have the concept of an organisation & their
    # self-assessments, so right now this is showing you _all_ self-assessments
    # in the system, as if GEC was single-tenant.
    #
    # This could _probably_ be one big fancy SQL but it's gonna be more
    # complicated than necessary, so you'll see some N+1 in the view. One day
    # we could make a SQL view or something.
    @sections = ActiveRecord::Base.connection.exec_query <<~SQL.squish
      SELECT sections.id, sections.title, sections.number, progress_values.chosen_option, count(progress_values.chosen_option)
      FROM sections
      JOIN questions on sections.id = questions.section_id
      JOIN answers on questions.id = answers.question_id
      JOIN progress_values ON answers.answer_value_type = 'ProgressValue' AND answers.answer_value_id = progress_values.id
      WHERE survey = 1
      GROUP BY sections.id, sections.title, progress_values.chosen_option
    SQL

  end

end
