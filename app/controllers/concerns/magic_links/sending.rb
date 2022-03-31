# Module to contain common code when sending MagicLinks to employees, for
# the Assessment login or Library login.
module MagicLinks::Sending
  extend ActiveSupport::Concern

  def send_email(mailer_method:, not_permitted_error:)
    # Check the domain matches
    @email = params[:email]
    parsed_email = Mail::Address.new(@email)
    domain = parsed_email.domain

    unless @organisation.permitted_domains_array.include? domain
      flash.now[:alert] = not_permitted_error
      render :new, status: 422
      return
    end

    # Send them an email, show a confirmation page
    # TODO: Send in background
    EmployeeMailer.send(mailer_method, @email, @organisation.id).deliver_now

    render :check_your_email
  rescue Mail::Field::IncompleteParseError
    flash.now[:alert] = 'Please enter a valid email address'
    render :new, status: 422
  end
end
