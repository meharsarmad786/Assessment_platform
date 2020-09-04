# Responsible for the e-learning hub resources.
class ResourcesController < ApplicationController
  before_action :authenticate_user!, :find_organisation!, :ensure_paid!

  def index
    if @organisation.business?
      @resources = Resource.all('Business')
    else
      @resources = Resource.all('Education')
    end
  end

  def show
    @resource = Resource.fetch_by_id params[:id]
    unless @resource
      redirect_to resources_path, alert: "Sorry, we couldn't find that resource!"
    end
  end

  private

  def find_organisation!
    @organisation = current_user.owner_of

    unless @organisation
      redirect_to root_path, alert: 'You must be signed in as an organisation owner to view resources'
      return
    end
  end

  def ensure_paid!
    if @organisation.current_assessment.in_state? :unpaid
      redirect_to root_path, alert: 'You need to finish setting up your assessment to view resources'
      return
    end
  end
end
