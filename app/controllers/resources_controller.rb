# Responsible for the e-learning hub resources.
class ResourcesController < ApplicationController
  before_action :authenticate_user!

  def index
    unless current_user.owner_of
      redirect_to root_path, alert: 'You must be signed in as an organisation owner to view resources'
      return
    end

    if current_user.owner_of.business?
      @resources = Resource.all('business')
    else
      @resources = Resource.all('education')
    end
  end

  def show
    @resource = Resource.fetch_by_id params[:id]
    unless @resource
      redirect_to resources_path, alert: "Sorry, we couldn't find that resource!"
    end
  end
end
