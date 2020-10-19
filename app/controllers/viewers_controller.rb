# Responsible creating viewers for an organisation.
class ViewersController < ApplicationController
  before_action :find_organisation!
  before_action :find_emails!, only: :index

  def index; end

  # Iterate over provided emails, find or create a new user, and set the
  # `viewable_organisation_id` foreign key.
  def bulk_update
    emails = []
    addresses = organisation_params['viewers'].split(',').uniq

    unless addresses.any?
      flash.now[:alert] = 'Please provide at least one email.'
      render_index and return
    end

    unless valid? addresses
      flash.now[:alert] = 'An error occurred - all emails must end with one '\
                          "of your organisation's permitted domains."
      render_index and return
    end

    ActiveRecord::Base.transaction do
      addresses.each do |email|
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
    redirect_to root_path, notice: 'Viewers successfully added!'
  rescue ActiveRecord::RecordInvalid => e
    handle_error e and return
  end

  private

  def valid?(addresses)
    addresses.all? do |e|
      @organisation.permitted_domains_array.include? Mail::Address.new(e).domain
    end
  end

  def invite(viewer)
    viewer.skip_invitation = true
    viewer.invite! current_user
    viewer.save!
  end

  def handle_error(err)
    message = "Error creating viewers for organisation #{@organisation.id}"
    Rollbar.error err, message: message
    flash.now[:alert] = 'Oops, something went wrong. Please try again.'
    render_index and return
  end

  # Re-exposes the instance variable for the organisation emails before
  # re-rendering.
  def render_index
    find_emails!
    render :index
  end

  def find_emails!
    @emails = @organisation.viewers.map(&:email).join(',')
  end

  def find_organisation!
    @organisation = current_user.owner_of
  end

  def organisation_params
    params.require(:organisation).permit(:viewers)
  end
end
