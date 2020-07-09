# Responsible for the e-learning hub resources.
class ResourcesController < ApplicationController

  def index
    @resources = Resource.all
  end

  def show
    resources = Resource.all
    @resource = resources.first
  end

end
