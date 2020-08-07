# Completes a section of a self-assessment, for feature tests.
def complete_self_assessment_section(section)
  section.questions.each do |question|
    page.choose("answers_#{question.id}_yes")
  end
end

def complete_likert_section(section)
  section.questions.each do |question|
    page.choose("answers_#{section.question.id}_value_agree")
  end
end
