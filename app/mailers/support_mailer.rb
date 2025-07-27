class SupportMailer < ApplicationMailer
  # Send a request to the GEC office for a organisations demographic data.
  def request_demographic_data(organisation_id)
    @organisation = Organisation.find organisation_id
    # In production we want to send the email to Gem at the GEC (office@thegec.education).
    # In all other cases we want to send the email to techsupport@thegec.education
    email = ENV['SUPPORT_EMAIL_ADDRESS'].presence || 'techsupport@thegec.education'

    mail(
      to: email,
      subject: "#{@organisation.name} (#{organisation_id}) has requested their demographic data"
    )
  end

  # Send a request to the GEC office for student surveys add-on.
  def request_student_survey(organisation_id)
    @organisation = Organisation.find organisation_id
    # In production we want to send the email to Gem at the GEC (office@thegec.education).
    # In all other cases we want to send the email to techsupport@thegec.education
    email = ENV['SUPPORT_EMAIL_ADDRESS'].presence || 'techsupport@thegec.education'

    mail(
      to: email,
      subject: "#{@organisation.name} is interested in purchasing student surveys"
    )
  end
end
