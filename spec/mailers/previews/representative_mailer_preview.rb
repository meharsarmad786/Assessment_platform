class RepresentativeMailerPreview < ActionMailer::Preview
  def launch_self_assessment
    location = Location.where.not(representative: nil).last
    rep = location.representative
    rep.skip_invitation = true
    rep.invite!
    RepresentativeMailer.launch_self_assessment(rep.id, location.id, token: rep.raw_invitation_token)
  end
end
