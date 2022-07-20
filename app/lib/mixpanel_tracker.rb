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
        'User role': user_role,
        'Organisation type': user.organisation.organisation_type.capitalize,
        'Organisation name': user.organisation.name
      }, remote_ip)
    end

    def track_sign_in(user, remote_ip)
      user_id = mixpanel_user_id(user)
      user_role = mixpanel_user_role(user)

      # people properties
      $tracker.people.set_once(user_id, {
        'First login': Time.current
      })
      $tracker.people.set(user_id, {
        '$email': user.email,
        'Last login': Time.current,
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
        'User role': user_role,
        'Organisation name': user.organisation.name,
        'Organisation type': user.organisation.organisation_type.capitalize
      }, remote_ip)
    end

    def track_view_resource(user, resource, resource_type, remote_ip)
      user_id = mixpanel_user_id(user)
      user_role = mixpanel_user_role(user)

      $tracker.people.set_once(user_id, {
        'First resource viewed': Time.current
      })

      $tracker.people.set(user_id, {
        '$email': user.email,
        'User role': user_role,
        'Organisation type': user.organisation.organisation_type.capitalize,
        'Last resource viewed': Time.current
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
        'Organisation type': user.organisation.organisation_type.capitalize,
        'Organisation name': user.organisation.name
      }, remote_ip)
    end

    def track_view_results(user, assessment_type, remote_ip)
      user_id = mixpanel_user_id(user)
      user_role = mixpanel_user_role(user)

      $tracker.people.set_once(user_id, {
        'First results viewed': Time.current
      })

      $tracker.people.set(user_id, {
        '$email': user.email,
        'User role': user_role,
        'Last results viewed': Time.current
      })

      $tracker.people.increment(user_id, {
        'Number of results viewed': 1
      })

      $tracker.track(user_id, 'View results', {
        'Results type': assessment_type,
        '$email': user.email,
        'User role': user_role,
        'Organisation name': user.organisation.name,
        'Organisation type': user.organisation.organisation_type.capitalize
      }, remote_ip)
    end

    def track_add_action_plan_item(user, action_plan_item, item_type, remote_ip)
      user_id = mixpanel_user_id(user)
      user_role = mixpanel_user_role(user)

      $tracker.people.set_once(user_id, {
        'First custom item added': Time.current
      })

      $tracker.people.set(user_id, {
        '$email': user.email,
        'User role': user_role,
        'Last custom item added': Time.current
      })

      $tracker.people.increment(user_id, {
        'Number of custom items added': 1
      })

      $tracker.track(user_id, 'Add action plan item', {
        'Item type': item_type,
        '$email': user.email,
        'User role': user_role,
        'Deadline': action_plan_item.due_date&.to_date,
        'Priority level': action_plan_item.severity.humanize,
        'Category': action_plan_item.category.humanize,
        'Notes': action_plan_item.notes.present?,
        'Organisation name': user.organisation.name,
        'Organisation type': user.organisation.organisation_type.capitalize
      }, remote_ip)
    end

    # Track the mark type that's downloaded: Member | Bronze | Silver | Gold
    def track_download_mark(user, mark_type, remote_ip)
      user_id = mixpanel_user_id(user)

      $tracker.track(user_id, 'Download mark', {
        'Mark type': mark_type,
        'Organisation name': user.organisation.name,
        'Organisation type': user.organisation.organisation_type.capitalize
      }, remote_ip)
    end

    def track_action_plan_item_state(user, action_plan_item, action_plan_item_state, remote_ip)
      user_id = mixpanel_user_id(user)
      user_role = mixpanel_user_role(user)
      completed = action_plan_item_state == 'Complete'
      people_properties = {}

      # if action_plan_item is changing to 'Completed' then
      # set 'First item completed' (once)
      # and set the 'Last item completed' date (always)
      if completed
        $tracker.people.set_once(user_id, {
          'First item completed': Time.current
        })

        people_properties.merge!('Last item completed': Time.current)
      end

      $tracker.people.set(user_id, people_properties.merge!('User role': user_role))

      # if action_plan_item is changing to 'Completed' then increment count by 1
      # if action_plan_item is changing to 'Incompleted' then decrement count by 1
      $tracker.people.increment(user_id, {
        'Number of items completed': completed ? 1 : -1
      })

      $tracker.track(user_id, 'Change action plan item state', {
        'Deadline': action_plan_item.due_date&.to_date,
        'Priority level': action_plan_item.severity&.humanize,
        'Category': action_plan_item.category.humanize,
        'Notes': action_plan_item.notes.present?,
        'Item type': action_plan_item.recommendation_id.present? ? 'Suggested' : 'Custom',
        'Item state': action_plan_item_state,
        'Organisation name': user.organisation.name,
        'Organisation type': user.organisation.organisation_type.capitalize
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
