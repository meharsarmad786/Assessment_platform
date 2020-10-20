# Responsible creating viewers for an organisation.
class ViewersController < ApplicationController
  class DupeViewerError < StandardError; end

  def index
    organisation
    current_viewers
  end

  # Iterate over provided emails, find or create a new user, and set the
  # `viewable_organisation_id` foreign key.
  def bulk_update
    return render_failure!(:invalid) unless all_valid?

    ActiveRecord::Base.transaction do
      delete_old_viewers!
      create_new_viewers!
    end

    emails_to_send.each(&:deliver_now)
    redirect_to root_path, notice: 'Viewers successfully updated!'
  rescue DupeViewerError => e
    Rollbar.error e, message: "Error adding viewer: #{e.message}"
    flash.now[:alert] = "#{e.message} Please remove them from the list."
    current_viewers
    render :index
  rescue ActiveRecord::RecordInvalid => e
    message = "Error creating viewers for organisation #{organisation.id}"
    Rollbar.error e, message: message
    render_failure!(:generic)
  end

  private

  def render_failure!(type)
    flash.now[:alert] = errors[type]
    current_viewers
    render :index
  end

  def errors
    {
      generic: 'Oops, something went wrong. Please try again.',
      invalid: 'An error occurred - all emails must end with one of your '\
               "organisation's permitted domains."
    }
  end

  def all_valid?
    addresses.all? do |e|
      organisation.permitted_domains_array.include? Mail::Address.new(e).domain
    end
  end

  # Iterate through org's current viewers and remove them if their email is not
  # included in the form.
  def delete_old_viewers!
    organisation.viewers.each do |viewer|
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
         viewer.viewable_organisation_id != organisation.id
        message = "#{email} is already a viewer of another viewer for "\
                  'another organisation.'
        raise DupeViewerError, message
      end

      viewer.viewable_organisation_id = organisation.id

      if viewer.persisted?
        viewer.save!
        emails_to_send.push ViewerMailer.invite(viewer.id, organisation.id)
      else
        viewer.skip_invitation = true
        viewer.invite! current_user
        viewer.save!
        emails_to_send.push ViewerMailer.invite(
          viewer.id, organisation.id, viewer.raw_invitation_token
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

  # For populating the form which submits a comma separated email string.
  def current_viewers
    @current_viewers ||= current_viewer_emails.join(',')
  end

  def current_viewer_emails
    @current_viewer_emails ||= organisation.viewers.pluck(:email)
  end

  def organisation
    @organisation ||= current_user.owner_of
  end

  def organisation_params
    params.require(:organisation).permit(:viewers)
  end
end
