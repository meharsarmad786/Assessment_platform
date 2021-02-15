# Responsible showing a list of Users.
class Admins::UsersController < ApplicationController
  before_action :authenticate_admin!
  layout "admins"

  def index
    @users = User.all

    if params[:q].present?
      @users = @users.where("email LIKE ?", "%#{params[:q]}%")
    end

    @users = @users.page(params[:page])
  end
end
