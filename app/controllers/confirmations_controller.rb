class ConfirmationsController < Devise::ConfirmationsController
  private
  def after_confirmation_path_for(resource_name, resource)
    sign_in(resource)
    # This will eventually take the user to the next step in the signup/checkout
    # process, once we have payments in.
    # In the meantime, this could redirect to the 'Complete Self Assessment'
    # page (https://www.pivotaltracker.com/story/show/173332990).
    new_assessments_filter_path
  end
end
