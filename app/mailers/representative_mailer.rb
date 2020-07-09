class RepresentativeMailer < ApplicationMailer

  def launch_self_assessment(email, location_id)
    @email = email
    @location = Location.find location_id

    mail(
      to: @email,
      subject: "GEC Self-Assessment for #{@location.name}"
    )
  end

end
