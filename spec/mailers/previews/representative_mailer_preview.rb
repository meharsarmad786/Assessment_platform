class RepresentativeMailerPreview < ActionMailer::Preview
  def launch_self_assessment
    RepresentativeMailer.launch_self_assessment(Location.where.not(representative: nil).last.id)
  end
end
