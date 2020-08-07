# A class to provide some useful methods for reporting on a bunch of self	
# assessments. Takes in a set of self assessments (as an	
# ActiveRecord::Relation).	
class SelfAssessmentOverview	

  def initialize(self_assessments, assessment)	
    @self_assessments = self_assessments	
    @assessment = assessment
  end	

  # Number of people that answered `chosen_option` for a question	
  # in `section`.	
  def overall_score_for(section, chosen_option)	
    # We know they're progress values. Wider question / TODO when	
    # we have tickboxes for questions too. Probably just makes this	
    # more complicated.	
    value_join_clause = 'INNER JOIN progress_values ON answers.answer_value_id = progress_values.id'	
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

  def overall_do_now_questions_flagged(section)
    query = <<-SQL.squish
      SELECT
        question_id AS id,
        SUM(CASE
              WHEN progress_values.chosen_option = (CASE WHEN questions.reverse_score IS TRUE THEN 0 ELSE 2 END) THEN 1
              ELSE 0 END) AS negative_answers,
        SUM(count(*)) OVER (partition by question_id) AS total_answers
      FROM
        progress_values
        JOIN answers ON progress_values.id = answers.answer_value_id
        JOIN questions ON answers.question_id = questions.id
        JOIN sections ON sections.id = questions.section_id
        JOIN submissions ON answers.submission_id = submissions.id
      WHERE submissions.assessment_id = #{@assessment.id}
        AND questions.do_now IS TRUE
        AND sections.id = #{section.id}
        AND sections.survey = 1
      GROUP BY question_id
    SQL

    ActiveRecord::Base.connection.exec_query(query).length
  end

  def overall_do_next_questions_flagged(section)
    query = <<-SQL.squish
      SELECT
        question_id AS id,
        SUM(CASE
              WHEN progress_values.chosen_option = (CASE WHEN questions.reverse_score IS TRUE THEN 0 ELSE 2 END) THEN 1
              ELSE 0 END) AS negative_answers,
        SUM(count(*)) OVER (partition by question_id) AS total_answers
      FROM
        progress_values
        JOIN answers ON progress_values.id = answers.answer_value_id
        JOIN questions ON answers.question_id = questions.id
        JOIN sections ON sections.id = questions.section_id
        JOIN submissions ON answers.submission_id = submissions.id
      WHERE submissions.assessment_id = #{@assessment.id}
        AND questions.do_next IS TRUE
        AND sections.id = #{section.id}
        AND sections.survey = 1
      GROUP BY question_id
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

end
