# A class to provide some useful methods for reporting on a bunch of self	
# assessments. Takes in a set of self assessments (as an	
# ActiveRecord::Relation).	
class SelfAssessmentOverview	

  def initialize(self_assessments)	
    @self_assessments = self_assessments	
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

end