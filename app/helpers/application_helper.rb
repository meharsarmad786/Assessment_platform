module ApplicationHelper
  def back_url
    referer_url || 'javascript:history.back()'
  end

  # Returns an array of colour combinations, which are used for the
  # Section nodules
  def colours
    [
      { background: 'white', icon: 'black'},
      { background: 'pink', icon: 'red'},
      { background: 'yellow-dark', icon: 'green'},
      { background: 'blue-light-pastel', icon: 'purple-dark'},
      { background: 'orange-dark', icon: 'pink'},
      { background: 'green', icon: 'blue-light-pastel'},
      { background: 'red', icon: 'pink'},
      { background: 'yellow-dark', icon: 'red'},
      { background: 'pink', icon: 'green'},
      { background: 'blue-light-pastel', icon: 'red'},
      # TODO: change these to different colour combinations. I've just reused
      # the first two so we have the same number of colours as there are sections
      # in the longest assessment.
      { background: 'white', icon: 'black'},
      { background: 'pink', icon: 'red'},
      { background: 'yellow-dark', icon: 'green'},
      { background: 'blue-light-pastel', icon: 'purple-dark'},
      { background: 'orange-dark', icon: 'pink'},
      { background: 'green', icon: 'blue-light-pastel'},
    ]
  end

  # Takes a colour from a Dato resource and returns the matching Tailwind theme
  # colour so that it can be used for backgrounds & text.
  def theme_colour_from_dato(dato_colour)
    case dato_colour
    when 'dark blue'
      'blue-dark-sky'
    when 'light blue'
      'blue-light-pastel'
    when 'purple'
      'purple-dark'
    when 'yellow'
      'yellow-dark'
    when 'orange'
      'orange-dark'
    else
      dato_colour
    end
  end

  def markdown(text)
    Markdown.new(text).to_html.html_safe
  end

  # Get the correct name for employees, based on org type
  def employee_name_for(organisation)
    organisation.business? ? 'employee' : 'staff'
  end

  # No 'staffs'...
  def pluralized_employee_name_for(organisation)
    organisation.organisation_type == 'business' ? 'employees' : 'staff'
  end

  def organisation_name_for(organisation)
    organisation.organisation_type == 'business' ? 'organisation' : 'setting'
  end

  # Use this to preserve filter params between requests. Made originally for
  # ensuring when we load section results via AJAX we pass all the filter
  # params through
  def filterable_attr_params
    params.slice(*AggregatedAnswer.filterable_attributes).permit!
  end

  private

  # Rails doesn't sanitise HTTP_REFERER header used in `link_to :back` (it only
  # checks that the scheme isn't JavaScript (but it could be a nasty `data:`).
  # Let's do it ourselves.
  def referer_url
    if controller.respond_to?(:request)
      referer = controller.request.env['HTTP_REFERER']
      return referer if referer && %w[http https].include?(URI(referer).scheme)
    end
  rescue URI::InvalidURIError
    nil
  end
end
