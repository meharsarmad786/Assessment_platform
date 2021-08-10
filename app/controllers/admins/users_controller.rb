# Controller responsible for allowing Admins to impersonate Users
class Admins::UsersController < Admins::BaseController
  before_action :authenticate_admin!
  before_action :authenticate_with_otp!

  layout "admins"

  def index
    if user_signed_in?
      flash[:alert] = I18n.t('admin_access.user_signed_in')
      redirect_to root_path
    end

    @users = User.all.order(created_at: :desc)

    if params[:q].present?
      @users = @users.where("email LIKE ?", "%#{params[:q]}%")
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
end
