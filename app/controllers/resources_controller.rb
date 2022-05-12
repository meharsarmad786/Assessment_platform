# Responsible for the e-learning hub resources.
class ResourcesController < ApplicationController
  before_action :authenticate_user_or_employee!, :find_organisation!, :ensure_paid!

  def index
    resource_type = @organisation.school? ? 'Education' : 'Business'
    @resources = Resource.all resource_type
    @categories = Resource.categories
    @organised_categories = Resource.organised_categories(@categories, @resources)
  end

  def category
    resource_type = @organisation.school? ? 'Education' : 'Business'
    category_id = params['category_id']
    @category = Resource.category(category_id)
    @resources = Resource.category_resources(resource_type, category_id)
  end

  def show
    @only_show_top_nav = true
    @resource = Resource.fetch_by_id params[:id]

    user = if current_employee.present?
      current_employee
    else
      current_user
    end
    resource_type = @organisation.school? ? 'Education' : 'Business'
    if @resource
      track_view_resource(user, @resource, resource_type, request.remote_ip)
    else
      redirect_to resources_path, alert: "Sorry, we couldn't find that resource!"
    end
  end

  private

  def find_organisation!
    @organisation = if current_employee.present?
      current_employee.organisation
    else
      current_user.organisation || current_user.viewable_organisation
    end

    unless @organisation
      redirect_to root_path, alert: 'You must be signed in as an organisation '\
                                    'owner or rep to view resources'
    end

    if @organisation.present? && @organisation.membership_active?
      redirect_to root_path, alert: 'You must have an active membership to '\
                                    'view resources'
    end
  end

  def ensure_paid!
    if @organisation.current_assessment.in_state? :unpaid
      redirect_to root_path, alert: 'You need to finish setting up your '\
                                    'assessment to view resources'
    end
  end

  def authenticate_user_or_employee!
    unless user_signed_in? || current_employee.present?
      message = "If you're a member of staff at an organisation/school that " \
                'uses the GEC, you need a link to access the library; ' \
                "ask your GEC representative or champion. If you're a GEC user, " \
                'please sign in.'
      flash[:alert] = message
      redirect_to root_url
    end
  end

  def track_view_resource(user, resource, resource_type, remote_ip)
    MixpanelTracker.track_view_resource(user, resource, remote_ip, { resource_type: resource_type })
  end
end
