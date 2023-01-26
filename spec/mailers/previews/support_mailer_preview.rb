class SupportMailerPreview < ActionMailer::Preview
  def request_demographic_data
    SupportMailer.request_demographic_data(Organisation.last.id)
  end

  def request_student_survey
    SupportMailer.request_student_survey(Organisation.last.id)
  end
end
