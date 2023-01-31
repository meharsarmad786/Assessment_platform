class SupportMailer < ApplicationMailer
  # Send a request to the GEC office for a organisations demographic data.
  def request_demographic_data(organisation_id)
    @organisation = Organisation.find organisation_id
    # In production we want to send the email to Gem at the GEC (office@thegec.org).
    # In all other cases we want to send the email to dev@pixielabs.io
    email = Rails.env.production? ? ENV['EMAIL_PRODUCTION'] : ENV['EMAIL_TEST']

    mail(
      to: email,
      subject: "#{@organisation.name} (#{organisation_id}) has requested their demographic data"
    )
  end

  # Send a request to the GEC office for student surveys add-on.
  def request_student_survey(organisation_id)
    @organisation = Organisation.find organisation_id
    # In production we want to send the email to Gem at the GEC (office@thegec.org).
    # In all other cases we want to send the email to dev@pixielabs.io
    email = Rails.env.production? ? ENV['EMAIL_PRODUCTION'] : ENV['EMAIL_TEST']

    mail(
      to: email,
      subject: "#{@organisation.name} is interested in purchasing student surveys"
    )
  end
end
