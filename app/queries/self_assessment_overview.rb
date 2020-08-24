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

  def questions_flagged_as(section, flag_type)
    query = <<-SQL.squish
      SELECT DISTINCT question_id
      FROM
        progress_values
        JOIN answers ON progress_values.id = answers.answer_value_id
        JOIN questions ON answers.question_id = questions.id
        JOIN sections ON sections.id = questions.section_id
        JOIN submissions ON answers.submission_id = submissions.id
      WHERE submissions.assessment_id = #{@assessment.id}
        AND questions.#{flag_type} IS TRUE
        AND sections.id = #{section.id}
        AND sections.survey = 1
        AND progress_values.chosen_option = (CASE WHEN questions.reverse_score IS TRUE THEN 0 ELSE 2 END)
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

  # Takes a self assessment question and a location and returns the selected
  # option.
  def question_response_for_location(location, question)
    ProgressValue.find(
      location.self_assessment_submission
        .answers
        .find_by(question_id: question.id)
        .answer_value_id
    ).chosen_option
  end

  # Takes a **Employee** Section or Question and returns the combined score for
  # the equivalent **Representative** section or question
  def combined_score_for(data)
    if data.class.name == "Section"
      # Find correct Self-assessment Section
      section = Section
        .find_by(
          number: data.number,
          survey: :representative,
          organisation_type: data.organisation_type
        )

      get_score = lambda { |enum_value| overall_score_for(section, enum_value) }
    elsif data.class.name == "Question"
      # Find correct Self-assessment Question
      question = Question
        .joins(:section)
        .find_by(
          number: data.number,
          sections: {
            number: data.section.number,
            survey: :representative,
            organisation_type: data.section.organisation_type
          }
        )

      get_score = lambda { |enum_value| question_score_for(question, enum_value) }
    else
      raise "You need to pass in a Section or a Question"
    end

    # Calculate the scores for each response option
    scores = Hash.new
    ProgressValue.chosen_options.each do | enum_key, enum_value |
      scores[enum_key.to_sym] = get_score.call(enum_value)
    end

    # Return the combined value.
    case scores.values.sum
    when scores[:yes]
      # all responses were :yes
      return :yes
    when scores[:no]
      # all responses were :no
      return :no
    when scores[:dont_know]
      # all responses were :dont_know
      return :dont_know
    else
      # otherwise return :in_progress
      return :in_progress
    end
  end
end
