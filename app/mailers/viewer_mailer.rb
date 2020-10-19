class ViewerMailer < ApplicationMailer
  def invite(user_id, organisation_id, token = nil)
    @user = User.find user_id
    @organisation = Organisation.find organisation_id
    @token = token

    mail(
      to: @user.email,
      subject: "You've been invited to view results for #{@organisation}")
  end
end
