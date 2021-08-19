# A class to provide some useful methods for reporting on a bunch of self
# assessments. Takes in a set of self assessments (as an
# ActiveRecord::Relation).
class SelfAssessmentOverview
  def initialize(self_assessments, assessment)
    @self_assessments = self_assessments
    @assessment = assessment

    # Produce a hash like:
    #
    # { [question_id, chosen_option] => locations[] }
    @locations_with_answers = @assessment.locations
      .select("q.id AS question_id, pv.chosen_option, locations.*")
      .joins(:submissions)
      .joins("INNER JOIN answers a ON submissions.id = a.submission_id")
      .joins("INNER JOIN progress_values pv ON a.answer_value_id = pv.id")
      .joins("INNER JOIN questions q ON a.question_id = q.id")
      .joins("INNER JOIN self_assessments ON submissions.result_id = self_assessments.id")
      .where(self_assessments: { id: @self_assessments })
      .group_by { |row| [row.question_id, row.chosen_option] }

    puts @locations_with_answers.inspect
  end

  # Number of people that answered `chosen_option` for a question
  # in `section`.
  def overall_score_for(section, chosen_option)
    value_join_clause = <<~SQL.squish
      INNER JOIN progress_values ON 
        answers.answer_value_id = progress_values.id 
        AND answers.answer_value_type = 'ProgressValue'
    SQL
    Answer.
      joins(:submission, :question).
      joins(value_join_clause).
      # Only these self assessments
      where(submissions: {result_id: @self_assessments}).
      # Only this option
      where(progress_values: {chosen_option: chosen_option}).
      # Only this section
      where(questions: {section_id: section.id}).
      count
  end

  def number_of_flagged_questions(section)
    query = <<-SQL.squish
      SELECT DISTINCT question_id
      FROM
        progress_values
        JOIN answers ON progress_values.id = answers.answer_value_id
        JOIN questions ON answers.question_id = questions.id
        JOIN sections ON sections.id = questions.section_id
        JOIN surveys ON sections.survey_id = surveys.id
        JOIN submissions ON answers.submission_id = submissions.id
        JOIN self_assessments ON self_assessments.id = submissions.result_id
      WHERE submissions.assessment_id = #{@assessment.id}
        AND questions.important IS TRUE
        AND sections.id = #{section.id}
        AND surveys.respondent_type = 1
        AND progress_values.chosen_option = (CASE WHEN questions.reverse_score IS TRUE THEN 0 ELSE 2 END)
        AND self_assessments.id IN (#{@self_assessments.pluck('id').join(', ')})
    SQL

    ActiveRecord::Base.connection.exec_query(query).length
  end

  # As above, but for a particular question
  def question_score_for(question, chosen_option)
    # Similar notes to above.

    # I'm finding myself writing this a lot. This is because of our polymorphic
    # association (still worried that is going to cause us problems down the
    # line!); we have to be explicit about which table we want to join on to.
    value_join_clause = 'INNER JOIN progress_values ON answers.answer_value_id = progress_values.id'
    Answer.
      joins(:submission, :question).
      joins(value_join_clause).
      # Only these self assessments
      where(submissions: {result_id: @self_assessments}).
      # Only this option
      where(progress_values: {chosen_option: chosen_option}).
      # Only this question
      where(question: question).
      count
  end

  def flagged_locations_for(question)
    flaggable_answer = question.reverse_score? ? 'yes' : 'no'

    value_join_clause = 'INNER JOIN progress_values ON answers.answer_value_id = progress_values.id'

    flagged_submissions = Submission.
      includes(:location).
      joins(:answers).
      joins(value_join_clause).
      # Only these self assessments
      where(assessment: @assessment).
      # Only NO answers!
      where(progress_values: {chosen_option: ProgressValue.chosen_options[flaggable_answer]}).
      # Only this question
      where(answers: {question_id: question.id})

    # This may be an array with one nil, if the submissions are not location
    # bound. That should still be flagged, just no tooltip.
    flagged_submissions.map(&:location)
  end

  # Returns the chosen options given to a question, in a nice order, missing
  # out ones that no one answered. Used to construct the breakdown of answers.
  def answers_for(question)
    answers_given = @locations_with_answers
      .keys
      .select { |question_id, _| question_id == question.id }
      .map(&:last)

    %w(yes in_progress no dont_know).select { |chosen_option| answers_given.include? chosen_option }
  end

  def locations_that_answered(question, chosen_option)
    chosen_option_as_integer = ProgressValue.chosen_options.select{|k,v| v == chosen_option}.keys[0]
    @locations_with_answers[[question.id, chosen_option_as_integer.to_s]]
  end
end
