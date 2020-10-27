# Responsible creating viewers for an organisation.
class ViewersController < ApplicationController
  before_action :authenticate_user!, :find_organisation!,
                :check_user_authorised!, :find_current_viewers!

  class DupeViewerError < StandardError; end

  def index; end

  # Iterate over provided emails, find or create a new user, and set the
  # `viewable_organisation_id` foreign key.
  def bulk_update
    unless all_valid?
      flash.now[:alert] = 'An error occurred - all emails must end with one '\
                          "of your organisation's permitted domains."
      render :index and return
    end

    ActiveRecord::Base.transaction do
      delete_old_viewers!
      create_new_viewers!
    end

    emails_to_send.each(&:deliver_now)
    redirect_to edit_user_registration_path, notice: 'Viewers successfully updated!'
  rescue DupeViewerError => e
    message = "Error adding viewer for organisation #{@organisation.id}: "\
              "#{e.message}"
    Rollbar.error e, message: message
    flash.now[:alert] = "#{e.message} Please remove them from the list."
    render :index
  rescue ActiveRecord::RecordInvalid => e
    message = "Error creating viewers for organisation #{@organisation.id}"
    Rollbar.error e, message: message
    flash.now[:alert] = 'Oops, something went wrong. Please try again.'
    render :index
  end

  private

  def check_user_authorised!
    unless @organisation
      flash[:alert] = 'You do not have permission to do that'
      redirect_to :root
    end
  end

  def all_valid?
    addresses.all? do |e|
      @organisation.permitted_domains_array.include? Mail::Address.new(e).domain
    end
  end

  # Iterate through org's current viewers and remove them if their email is not
  # included in the form.
  def delete_old_viewers!
    @organisation.viewers.each do |viewer|
      unless addresses.include? viewer.email
        viewer.update! viewable_organisation_id: nil
      end
    end
  end

  def create_new_viewers!
    addresses.each do |email|
      # Do nothing if this email matches a current viewer.
      next if current_viewer_emails.include? email

      viewer = User.find_or_initialize_by email: email

      if viewer.viewable_organisation_id &&
         viewer.viewable_organisation_id != @organisation.id
        message = "#{email} is already a viewer of another viewer for "\
                  'another organisation.'
        raise DupeViewerError, message
      end

      viewer.viewable_organisation_id = @organisation.id
      viewer.otp_enabled = true

      if viewer.persisted?
        viewer.save!
        emails_to_send.push ViewerMailer.invite(viewer.id, @organisation.id)
      else
        viewer.skip_invitation = true
        viewer.invite! current_user
        viewer.save!
        emails_to_send.push ViewerMailer.invite(
          viewer.id, @organisation.id, viewer.raw_invitation_token
        )
      end
    end
  end

  def addresses
    @addresses ||= organisation_params['viewers']
                   .split(',')
                   .uniq
                   .map!(&:strip)
  end

  def emails_to_send
    @emails_to_send ||= []
  end

  def current_viewer_emails
    @current_viewer_emails ||= @organisation.viewers.pluck(:email)
  end

  # For populating the form which submits a comma separated email string.
  def find_current_viewers!
    @current_viewers = current_viewer_emails.join(',')
  end

  def find_organisation!
    @organisation = current_user.owner_of
  end

  def organisation_params
    params.require(:organisation).permit(:viewers)
  end
end
