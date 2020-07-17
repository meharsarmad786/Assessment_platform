class RepresentativeMailer < ApplicationMailer

  def launch_self_assessment(location_id)
    @location = Location.find location_id
    @representative = @location.representative

    # Re-invite the user here, so that we can get the token to put in the email.
    # It's kinda ugly, but I couldn't work out how to get the token here and
    # also not have to set the user's password when we create the user...
    @representative.skip_invitation = true
    @representative.invite!(@location.organisation.owner)

    mail(
      to: @representative.email,
      subject: "GEC Self-Assessment for #{@location.name}"
    )
  end

end
