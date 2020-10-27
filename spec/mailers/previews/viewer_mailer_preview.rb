class ViewerMailerPreview < ActionMailer::Preview
  def invite
    org = Organisation.last
    user = User.last
    user.skip_invitation = true
    user.invite!
    ViewerMailer.invite user.id, org.id, token: user.raw_invitation_token
  end
end
