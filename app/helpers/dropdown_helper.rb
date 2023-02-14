module DropdownHelper
  def dropdown_locations_path(survey_type)
    if survey_type == :self_assessment
      assessment_self_assessment_results_path(@assessment.id)
    else
      assessment_survey_results_path(@assessment.id, survey_type)
    end
  end

  def dropdown_filtered_locations_path(survey_type, filter_params)
    if survey_type == :self_assessment
      assessment_self_assessment_results_path(@assessment.id, filter_params)
    else
      assessment_survey_results_path(@assessment.id, survey_type, filter_params)
    end
  end

  def dropdown_departments_path(survey_type, filter_params)
    if survey_type == :self_assessment
      assessment_self_assessment_results_path(@assessment.id, filter_params)
    else
      assessment_survey_results_path(@assessment.id, survey_type, filter_params)
    end
  end

  def dropdown_assessment_year_path(assessment, survey_type)
    if survey_type == :self_assessment
      assessment_self_assessment_results_path(assessment.id)
    else
      assessment_survey_results_path(assessment.id, survey_type)
    end
  end

  # Takes an assessment, and returns the appropriate styles for that option
  # in the dropdown.
  def year_styles(assessment, survey_type)
    highlight_year = @assessment.id == assessment.id &&
        !current_page?(comparison_assessment_survey_results_path(survey_type: survey_type))

    dropdown_option_styles(highlight_year)
  end

  # Returns the appropriate styles for the year-on-year option
  # in the dropdown.
  def comparison_styles(survey_type)
    highlight_year_on_year = current_page?(comparison_assessment_survey_results_path(survey_type: survey_type))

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
  def assessment_dropdown_copy(survey_type)
    if current_page?(comparison_assessment_survey_results_path(survey_type: survey_type))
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
  def render_year_on_year?(survey_type, completed_assessments)
    survey_type != :self_assessment && completed_assessments.count > 1
  end

  def supports_groups?(survey_type:)
    survey_type != :student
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
