class SurveyEditor
  def initialize(survey)
    @survey = survey
  end

  def add_child_question?(question)
    (@survey.employee? || @survey.student?) &&
      @survey.draft? &&
      !question.parent_question.present? &&
      (question.likert? || question.likert_na?)
  end

  def can_add_recommendations?
    @survey.employee? || @survey.student?
  end

  def can_add_likert_questions?
    @survey.employee? || @survey.student?
  end

  def can_add_progress_questions?
    @survey.representative?
  end

  def can_add_tick_questions?
    true
  end

  def can_question_be_mapped?(question)
    question.likert? && @survey.employee?
  end
end
