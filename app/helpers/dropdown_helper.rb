module DropdownHelper
  # Takes an assessment, and returns the appropriate styles for that option
  # in the dropdown.
  def year_styles(assessment)
    highlight_year = @assessment.id == assessment.id &&
        !current_page?(comparison_assessment_employee_results_path)

    dropdown_option_styles(highlight_year)
  end

  # Returns the appropriate styles for the year-on-year option
  # in the dropdown.
  def comparison_styles
    highlight_year_on_year = current_page?(comparison_assessment_employee_results_path)

    dropdown_option_styles(highlight_year_on_year)
  end

  # Returns the appropriate styles for the location option in the dropdown.
  def highlighted_option_styles(option, currently_selected: nil)
    highlight_location = currently_selected == option

    dropdown_option_styles(highlight_location)
  end

  # Returns the appropriate styles for the overall option in
  # the location dropdown.
  def combined_location_styles
    highlight_overall = current_user.owner_of.present? && @location.nil?

    dropdown_option_styles(highlight_overall)
  end

  # Returns the correct copy for button that opens the dropdown.
  def assessment_dropdown_copy
    if current_page?(comparison_assessment_employee_results_path)
      'Year-on-year'
    else
      @assessment.created_at.year
    end
  end

  # Returns the correct copy for button that opens the dropdown.
  def selected_dropdown_copy(selected = nil, attr: :name, default: 'Overall')
    selected.nil? ? default : selected.send(attr)
  end

  # Method to determine if the year-on-year option should be rendered.
  # Returns a bool.
  def render_year_on_year?(completed_assessments)
    completed_assessments.count > 1 && (
      current_page?(assessment_employee_results_path) ||
        current_page?(comparison_assessment_employee_results_path)
    )
  end

  private

  # Takes a condition, and returns the appropriate styles for that option
  # in the dropdown.
  def dropdown_option_styles(condition)
    style_string = 'dropdown-links'

    style_string << if condition
      ' active'
    else
      ' inactive'
    end

    style_string
  end
end
