class RepresentativeMailerPreview < ActionMailer::Preview
  def launch_self_assessment
    RepresentativeMailer.welcome(User.last.email, Location.last.id)
  end
end
