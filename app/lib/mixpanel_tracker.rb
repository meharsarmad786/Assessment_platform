# Wrapper around Mixpanel events
class MixpanelTracker
  class << self
    def track_sign_up(user, remote_ip)
      user_id = mixpanel_user_id(user)
      user_role = mixpanel_user_role(user)

      # people properties
      $tracker.people.set(user_id, {
        '$email': user.email,
        '$created': user.created_at,
        'Organisation type': user.organisation.organisation_type.capitalize,
        'Organisation name': user.organisation.name,
        'User role': user_role
      })

      # track the event + super properties... (we will register them manually with every event)
      $tracker.track(user_id, 'Sign up', {
        '$email': user.email,
        'User role': user_role
      }, remote_ip)
    end

    def track_sign_in(user, remote_ip)
      user_id = mixpanel_user_id(user)
      user_role = mixpanel_user_role(user)

      # people properties
      $tracker.people.set_once(user_id, {
        'First login': Date.current
      })
      $tracker.people.set(user_id, {
        '$email': user.email,
        'Last login': Date.current,
        'Organisation name': user.organisation.name,
        'Organisation type': user.organisation.organisation_type.capitalize,
        'User role': user_role
      })

      # increment number of logins
      $tracker.people.increment(user_id, {
        'Number of logins': 1
      })

      # track the event + super properties... (we will register them manually with every event)
      $tracker.track(user_id, 'Log in', {
        '$email': user.email,
        'User role': user_role
      }, remote_ip)
    end

    def track_view_resource(user, resource, resource_type, remote_ip)
      user_id = mixpanel_user_id(user)
      user_role = mixpanel_user_role(user)

      $tracker.people.set_once(user_id, {
        'First resource viewed': Date.current
      })

      $tracker.people.set(user_id, {
        '$email': user.email,
        'User role': user_role,
        'Organisation type': user.organisation.organisation_type.capitalize,
        'Last resource viewed': Date.current
      })

      $tracker.people.increment(user_id, {
        'Number of resources viewed': 1
      })

      $tracker.track(user_id, 'View resource', {
        'Resource category': resource.category.map(&:name).join(', '),
        'Resource media type': resource.media_type.name,
        'Resource type': resource_type,
        '$email': user.email,
        'User role': user_role,
        'Organisation type': user.organisation.organisation_type.capitalize
      }, remote_ip)
    end

    def track_view_results(user, assessment_type, remote_ip)
      user_id = mixpanel_user_id(user)
      user_role = mixpanel_user_role(user)

      $tracker.people.set_once(user_id, {
        'First results viewed': Date.current
      })

      $tracker.people.set(user_id, {
        '$email': user.email,
        'User role': user_role,
        'Last results viewed': Date.current
      })

      $tracker.people.increment(user_id, {
        'Number of results viewed': 1
      })

      $tracker.track(user_id, 'View results', {
        'Results type': assessment_type,
        '$email': user.email,
        'User role': user_role
      }, remote_ip)
    end

    def track_add_action_plan_item(user, plan_item_params, item_type, remote_ip)
      user_id = mixpanel_user_id(user)
      user_role = mixpanel_user_role(user)
      category = if plan_item_params.key?(:recommendation_id)
        Recommendation.find(plan_item_params[:recommendation_id]).category.capitalize
      else
        plan_item_params[:category].capitalize
      end

      $tracker.people.set_once(user_id, {
        'First custom item added': Date.current
      })

      $tracker.people.set(user_id, {
        '$email': user.email,
        'User role': user_role,
        'Last custom item added': Date.current
      })

      $tracker.people.increment(user_id, {
        'Number of custom items added': 1
      })

      $tracker.track(user_id, 'Add action plan item', {
        'Item type': item_type,
        '$email': user.email,
        'User role': user_role,
        'Deadline': plan_item_params[:due_date],
        'Priority level': plan_item_params[:severity].capitalize,
        'Category': category,
        'Notes': plan_item_params[:notes].empty? ? false : true
      }, remote_ip)
    end
  
    # Track the mark type that's downloaded: Member | Bronze | Silver | Gold
    def track_download_mark(user, mark_type, remote_ip)
      user_id = mixpanel_user_id(user)

      $tracker.track(user_id, 'Download mark', {
        'Mark type': mark_type,
      }, remote_ip)
    end

    private

    def mixpanel_user_role(user)
      if user.is_a?(Employee)
        'Employee'
      elsif user.is_a?(User)
        if user.type == :permitted_viewer
          'Viewer'
        else
          user.type.to_s.capitalize
        end
      end
    end

    def mixpanel_user_id(user)
      if user.is_a?(User)
        "user-#{user.id}"
      elsif user.is_a?(Employee)
        "employee-#{user.id}"
      end
    end
  end
end
