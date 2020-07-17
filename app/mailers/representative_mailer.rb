class RepresentativeMailer < ApplicationMailer

  def launch_self_assessment(rep, location_id)
    @representative = rep
    @location = Location.find location_id

    mail(
      to: @representative.email,
      subject: "GEC Self-Assessment for #{@location.name}"
    )
  end

end
