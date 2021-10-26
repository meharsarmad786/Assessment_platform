class EmployeeMailer < ApplicationMailer
  # Send a magic link to an email address. Passing IDs to protect against any
  # background job issues with serialising models.
  def magic_link(email, organisation_id)
    @email = email
    @organisation = Organisation.find organisation_id
    token = MagicLink.for(email, @organisation)

    @magic_link = employees_sign_in_url(token: token)

    mail(
      to: @email,
      subject: 'Your GEC sign-in link'
    )
  end

  # Send a library magic link to an email address. Passing IDs to protect
  # against any background job issues with serialising models.
  def library_magic_link(email, organisation_id)
    @email = email
    @organisation = Organisation.find organisation_id
    token = MagicLink.for(email, @organisation)

    @magic_link = employees_library_sign_in_url(token: token)

    mail(
      to: @email,
      subject: 'Your GEC sign-in link'
    )
  end
end
