class RepresentativeMailer < ApplicationMailer

  def launch_self_assessment(representative_id, location_id, token: nil)
    @representative = User.find representative_id
    @location = Location.find location_id
    @token = token

    mail(
      to: @representative.email,
      subject: "GEC Self-Assessment for #{@location.name}"
    )
  end

end
