module DropdownHelper
  # Takes an assessment, and returns the appropriate styles for that option
  # in the dropdown.
  def year_styles(assessment)
    style_string = 'dropdown-links'

    style_string << if @assessment.id == assessment.id &&
        !current_page?(comparison_assessment_employee_results_path)
      ' active'
    else
      ' inactive'
    end

    style_string
  end

  # Returns the appropriate styles for the year-on-year option
  # in the dropdown.
  def comparison_styles
    style_string = 'dropdown-links'

    style_string << if current_page?(comparison_assessment_employee_results_path)
      ' active'
    else
      ' inactive'
    end

    style_string
  end

  # Returns the correct copy for button that opens the dropdown.
  def dropdown_button_copy
    if current_page?(comparison_assessment_employee_results_path)
      'Year-on-year'
    else
      @assessment.created_at.year
    end
  end

  # Method to determine if the year-on-year option should be rendered.
  # Returns a bool.
  def render_year_on_year?(completed_assessments)
    completed_assessments.count > 1 && (
      current_page?(assessment_employee_results_path) ||
        current_page?(comparison_assessment_employee_results_path)
    )
  end
end
