# Controller responsible for allowing Admins to impersonate Users
class Admins::UsersController < Admins::BaseController
  before_action :set_user, except: [:index, :resend_self_assessment_invite]

  def index
    if user_signed_in?
      flash[:alert] = I18n.t('admin_access.user_signed_in')
      redirect_to root_path
    end

    fetch_users!
  end

  # GET admins/users/:id/edit
  def edit
  end

  # PATCH/PUT admins/users/:id
  def update
    # Currently this action only updates email addresses.
    # When an email address is updated, we also want to trigger a password reset
    # and a 2FA reset so the old user can no longer log in.
    temp_password = SecureRandom.hex
    if @user.update(user_params.merge(password: temp_password, password_confirmation: temp_password, last_otp_at: nil))
      # check whether a user has accepted their invitation to be a representative
      if @user.unaccepted_rep?
        @user.skip_invitation = true
        @user.invite!
        @user.representative_for.find_each do |location|
          mail = RepresentativeMailer.launch_self_assessment(@user.id, location.id, token: @user.raw_invitation_token)
          mail.deliver_now
        end
      else
        # send_reset_password_instructions email is only sent if the user has no invite token.
        @user.update(invitation_token: nil) if @user.invitation_token.present?
        @user.send_reset_password_instructions
      end

      redirect_to admins_users_path, notice: 'User was successfully updated.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # Allows an Admin is impersonate a User
  def impersonate
    sign_in @user
    redirect_to root_path
  end

  # Allows an Admin to stop impersonating a User
  def stop_impersonating
    sign_out @user
    redirect_to admins_users_path
  end

  # Allows an Admin to reset a user's 2fa
  def reset_2fa
    if @user.update(last_otp_at: nil)
      flash[:notice] = "You've reset #{@user.email}'s 2FA."
    else
      message = <<~MESSAGE.strip
        Something went wrong. Please contact Pixie Labs.
        These are the errors: #{@user.errors.full_messages.to_sentence}
      MESSAGE
      flash[:alert] = message
    end
    redirect_to admins_users_path(q: params[:q])
  end

  # Allows an Admin to re-send a rep's self-assessment invitation
  def resend_self_assessment_invite
    ActiveRecord::Base.transaction do
      user = User.find(params[:id])
      unless user.unaccepted_rep?
        message = <<~MESSAGE.strip
          You cannot perform this action for this user.
          Please ask Pixie labs to investigate user with id = #{user.id}.
        MESSAGE
        flash.now[:alert] = message
        fetch_users!
        render 'index', status: :bad_request
        return
      end

      # Don't send the default invitation email
      user.skip_invitation = true
      user.invite!

      user.representative_for.find_each do |location|
        mail = RepresentativeMailer.launch_self_assessment(user.id, location.id, token: user.raw_invitation_token)
        mail.deliver_now
      end

      location_count = user.representative_for.count
      flash[:notice] = "You've re-sent #{user.email} their self-assessment #{"email".pluralize(location_count)}"
      redirect_to admins_users_path(q: params[:q])
    end
  rescue StandardError
    message = <<~MESSAGE.strip
      Something went wrong. Please contact Pixie Labs.
      Please ask Pixie labs to investigate user with id = #{params[:id]}.
    MESSAGE
    flash[:alert] = message
    fetch_users!
    render 'index', status: :bad_request
  end

  def destroy
    user = User.find(params[:id])
    if user.deletable?
      if user.destroy
        flash[:notice] = 'User deleted.'
      else
        flash[:alert] = "Couldn't delete user. #{user.errors.full_messages.to_sentence}"
      end
    else
      flash[:alert] = 'User that is an owner of an organisation or a representative for a location cannot be deleted.'
    end
    redirect_to admins_users_path
  end

  private

  def set_user
    @user = User.find(params[:id])
  end

  def user_params
    params.require(:user).permit(:email)
  end

  # Method to fetch and filter all the users from the DB.
  def fetch_users!
    @users = User.includes(:owner_of, representative_for: { assessment: :organisation })
      .all
      .order(created_at: :desc)

    if params[:q].present?
      @query_params = params[:q].downcase.strip
      @users = @users.where('email LIKE ?', "%#{@query_params}%")
    end

    @users = @users.page(params[:page])
  end
end
