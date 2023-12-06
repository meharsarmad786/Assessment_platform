# Responsible for the e-learning hub resources.
class ResourcesController < ApplicationController
  before_action :authenticate_user_or_employee!, :find_organisation!, :ensure_paid!

  def index
    @resources = Resource.all 'Education'
    @categories = Resource.categories
    @organised_categories = Resource.organised_categories(@categories, @resources)
  end

  def category
    category_id = params['category_id']
    @category = Resource.category(category_id)
    @resources = Resource.category_resources('Education', category_id)
  end

  def show
    @only_show_top_nav = true
    @resource = begin
      Resource.fetch_by_id params[:id]
    rescue Graphlient::Errors::GraphQLError => error
      Rollbar.error(error)
      nil
    end
    user = current_employee.present? ? current_employee : current_user

    unless @resource
      return redirect_to resources_path, alert: "Sorry, we couldn't find that resource!"
    end

    unless current_admin
      MixpanelTracker.track_view_resource(user, @resource, 'Education', request.remote_ip)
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

    if @organisation.present? && !@organisation.membership_active?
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
end
