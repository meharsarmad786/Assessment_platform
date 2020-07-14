class RepresentativeMailer < ApplicationMailer

  def launch_self_assessment(location_id)
    @location = Location.find location_id
    @representative = @location.representative

    mail(
      to: @representative.email,
      subject: "GEC Self-Assessment for #{@location.name}"
    )
  end

end
