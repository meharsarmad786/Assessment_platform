# A class to provide some useful methods for reporting on a bunch of
# assessments. Takes in a set of assessments (as an
# ActiveRecord::Relation) and a type string to control which tables to `join`.
class AssessmentOverview

  def initialize(assessments)
    @assessments = assessments
    # We know they're value type from the Class name. Wider question / TODO when
    # we have tickboxes for questions too. Probably just makes this
    # more complicated.
    if @assessments.first.class.name == 'EmployeeAssessment'
      @value_join_clause = 'INNER JOIN likert_values ON answers.answer_value_id = likert_values.id'
      @value_type = :likert_values
    elsif @assessments.first.class.name == 'SelfAssessment'
      @value_join_clause = 'INNER JOIN progress_values ON answers.answer_value_id = progress_values.id'
      @value_type = :progress_values
    end
  end

  # Number of people that answered `chosen_option` for a question
  # in `section`.
  def overall_score_for(section, chosen_option)
    # if there are no assessments return nil
    return nil if @assessments.none?

    Answer.
      joins(:submission, :question).
      joins(@value_join_clause).
      # Only these assessments
      where(submissions: {result_id: @assessments}).
      # Only this option
      where(@value_type => {chosen_option: chosen_option}).
      # Only this section
      where(questions: {section_id: section.id}).
      count
  end

  # As above, but for a particular question
  def question_score_for(question, chosen_option)
    # if there are no assessments return nil
    return nil if @assessments.none?

    Answer.
      joins(:submission, :question).
      joins(@value_join_clause).
      # Only these assessments
      where(submissions: {result_id: @assessments}).
      # Only this option
      where(@value_type => {chosen_option: chosen_option}).
      # Only this question
      where(question: question).
      count
  end
end
