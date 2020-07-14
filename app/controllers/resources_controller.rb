# Responsible for the e-learning hub resources.
class ResourcesController < ApplicationController

  def index
    @resources = Resource.all
  end

  def show
    @resource = Resource.fetch_by_id params[:id]
    unless @resource
      redirect_to resources_path, alert: "Sorry, we couldn't find that resource!"
    end
  end

end
