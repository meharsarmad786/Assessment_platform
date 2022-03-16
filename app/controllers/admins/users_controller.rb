# Controller responsible for allowing Admins to impersonate Users
class Admins::UsersController < Admins::BaseController
  def index
    if user_signed_in?
      flash[:alert] = I18n.t('admin_access.user_signed_in')
      redirect_to root_path
    end

    @users = User.all.order(created_at: :desc)

    if params[:q].present?
      @query_params = params[:q].downcase.strip
      @users = @users.where('email LIKE ?', "%#{@query_params}%")
    end

    @users = @users.page(params[:page])
  end

  # Allows an Admin is impersonate a User
  def impersonate
    user = User.find(params[:id])
    sign_in user
    redirect_to root_path
  end

  # Allows an Admin to stop impersonating a User
  def stop_impersonating
    user = User.find(params[:id])
    sign_out user
    redirect_to admins_users_path
  end

  # Allows an Admin to reset a user's 2fa
  def reset_2fa
    user = User.find(params[:id])
    if user.update(last_otp_at: nil)
      flash[:notice] = "You've reset #{user.email}'s 2FA."
    else
      flash[:alert] = "Something went wrong. Please contact Pixie Labs. These are the errors: #{user.errors.full_messages.to_sentence}"
    end
    redirect_to admins_users_path(q: params[:q])
  end
end
