class ViewerMailer < ApplicationMailer
  def invite(user_id, organisation_id, token = nil)
    @email = User.find(user_id).email
    @organisation = Organisation.find organisation_id
    @token = token

    mail(
      to: @email,
      subject: "You've been invited to view results for #{@organisation.name}")
  end
end
