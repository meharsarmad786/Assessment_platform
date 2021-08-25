# A class to provide some useful methods for reporting on a bunch of self
# assessments. Takes in a set of self assessments (as an
# ActiveRecord::Relation).
class SelfAssessmentOverview
  def initialize(self_assessments, assessment)
    @self_assessments = self_assessments
    @assessment = assessment

    # TODO: Refactor this, as there's bound to be an easier way, I'm just
    # tweaking what's already here.
    locations = @assessment.locations
      .joins(:self_assessment_submission)
      .joins("INNER JOIN self_assessments ON submissions.result_id = self_assessments.id")
      .where(self_assessments: { id: @self_assessments })
    Rails.logger.info "Preloading <location, question, chosen_option> tuples..."
    @question_answers = locations.each_with_object({}) do |location, lacc|
      values = ProgressValue
        .includes(answer: [:submission, :question])
        .where(submissions: { id: location.self_assessment_submission })

      values.each do |value|
        question = value.answer.question

        lacc[question.id] ||= {}
        lacc[question.id][value.chosen_option] ||= []
        lacc[question.id][value.chosen_option].push location
      end
    end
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
    answers_given = @question_answers[question.id].keys
    %w(yes in_progress no dont_know).select { |chosen_option| answers_given.include? chosen_option }
  end

  def locations_that_answered(question, chosen_option)
    @question_answers[question.id][chosen_option]
  end
end
