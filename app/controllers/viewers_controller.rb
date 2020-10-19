# Responsible creating viewers for an organisation.
class ViewersController < ApplicationController
  before_action :find_organisation!

  def new; end

  def bulk_create
    emails = []
    emails_addresses = organisation_params['viewers'].split(',').uniq

    # Validate the emails here - are they all permitted domains?
    ActiveRecord::Base.transaction do
      emails_addresses.each do |email|
        viewer = User.find_or_initialize_by email: email
        viewer.viewable_organisation_id = @organisation.id
        # Check whether viewers that are already users should be sent an email?
        if viewer.persisted?
          viewer.save!
          emails.push ViewerMailer.invite(viewer.id, @organisation.id)
        end
        # Don't send the default Devise Invitable invitation email
        invite(viewer)
        # Add their email to be sent
        emails.push ViewerMailer.invite(
          viewer.id, @organisation.id, viewer.raw_invitation_token
        )
      end
    end

    # Send all the emails
    emails.each(&:deliver_now)
  rescue ActiveRecord::RecordInvalid => e
    handle e and return
  end

  private

  def invite(viewer)
    viewer.skip_invitation = true
    viewer.invite! current_user
    viewer.save!
  end

  def handle_error(err)
    message = "Error creating viewers for organisation #{@organisation.id}"
    Rollbar.error err, message: message
    flash.now[:alert] = 'Oops, something went wrong. Please try again.'
    render :new
  end

  def find_organisation!
    @organisation = current_user.owner_of
  end

  def organisation_params
    params.require(:organisation).permit(:viewers)
  end
end
