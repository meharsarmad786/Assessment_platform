# Completes a section of a self-assessment, for feature tests.
def complete_self_assessment_section(section)
  section.questions.each do |question|
    page.choose("answers_#{question.id}_yes")
  end
end

def complete_likert_section(section)
  section.questions.each do |question|
    page.choose("answers_#{question.id}_value_agree")
  end
end

# Safe way to trigger assessment closure. Assumes you're on the dashboard
def close_assessment!
  Sidekiq::Testing.inline! do
    click_link 'Close Assessment'
    # Wait for page to transition whilst still running Sidekiq inline.
    expect(page).to have_link 'View full employee results'
  end
end
