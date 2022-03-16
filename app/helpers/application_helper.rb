module ApplicationHelper
  def back_url
    referer_url || 'javascript:history.back()'
  end

  # Returns an array of colour combinations, which are used for the
  # Section nodules
  def colours
    [
      { background: 'white', icon: 'black' },
      { background: 'pink', icon: 'red' },
      { background: 'yellow-dark', icon: 'green' },
      { background: 'blue-light-pastel', icon: 'purple-dark' },
      { background: 'orange-dark', icon: 'pink' },
      { background: 'green', icon: 'blue-light-pastel' },
      { background: 'red', icon: 'pink' },
      { background: 'yellow-dark', icon: 'red' },
      { background: 'pink', icon: 'green' },
      { background: 'blue-light-pastel', icon: 'red' },
      # TODO: change these to different colour combinations. I've just reused
      # the first two so we have the same number of colours as there are sections
      # in the longest assessment.
      { background: 'white', icon: 'black' },
      { background: 'pink', icon: 'red' },
      { background: 'yellow-dark', icon: 'green' },
      { background: 'blue-light-pastel', icon: 'purple-dark' },
      { background: 'orange-dark', icon: 'pink' },
      { background: 'green', icon: 'blue-light-pastel' },
    ]
  end

  DATO_COLOUR_MAP = {
    'dark blue' => { text: 'text-blue-dark-sky', background: 'bg-blue-dark-sky' },
    'light blue' => { text: 'text-blue-light-pastel', background: 'bg-blue-light-pastel' },
    'purple' => { text: 'text-purple-dark', background: 'bg-purple-dark' },
    'yellow' => { text: 'text-yellow-dark', background: 'bg-yellow-dark' },
    'orange' => { text: 'text-orange-dark', background: 'bg-orange-dark' },
    'red' => { text: 'text-red', background: 'bg-red' },
    'white' => { text: 'text-white', background: 'bg-white' },
    'pink' => { text: 'text-pink', background: 'bg-pink' },
    'black' => { text: 'text-black', background: 'bg-black' },
    'green' => { text: 'text-green', background: 'bg-green' }
  }

  # Takes a colour from a Dato resource and returns the matching Tailwind theme
  # colour so that it can be used for backgrounds & text.
  def theme_colour_from_dato(dato_colour, type)
    colour_map = DATO_COLOUR_MAP[dato_colour]
    return '' unless colour_map
    colour_map[type]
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

  def comparison_params
    params.permit(:assessment_id, compare: [:assessment_id, :location_id, :department_id])
  end

  # Use this to preserve location params between requests. Made originally for
  # ensuring when we load section results via AJAX we pass all the filter
  # params through
  def location_params
    params.slice(:location).permit!
  end

  # A fallback-based t() that we use for demographics.
  def fallback_t(key, suffix)
    t "#{key}.#{suffix}", default: key.to_sym
  end

  def meets_minimum_granularity(assessment, question)
    aggregated_answers = AggregatedAnswer.where(assessment: assessment, question: question)
    return false unless aggregated_answers.present?

    # Sum number of responses
    total = aggregated_answers.where(question: question).sum('num_of_responses')
    total >= Rails.configuration.minimum_granularity
  end

  def dropdown_button_class(is_disabled:)
    is_disabled ? 'text-grey block px-4 py-2 text-sm bg-white w-full' : 'text-purple-700 block px-4 py-2 text-sm hover:bg-purple-100 hover:text-purple-900 bg-white w-full'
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
