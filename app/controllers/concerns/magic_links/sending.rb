# Module to contain common code when sending MagicLinks to employees, for
# the Assessment login or Library login.
module MagicLinks::Sending
  extend ActiveSupport::Concern

  def send_email(error_message, email_method)
    # Check the domain matches
    @email = params[:email]
    parsed_email = Mail::Address.new(@email)
    domain = parsed_email.domain

    unless @organisation.permitted_domains_array.include? domain
      flash.now[:alert] = error_message
      render :new, status: 422
      return
    end

    # Send them an email, show a confirmation page
    # TODO: Send in background
    EmployeeMailer.send(email_method, @email, @organisation.id).deliver_now

    render :check_your_email
  end
end
