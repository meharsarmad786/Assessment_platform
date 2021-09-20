module ActionPlanItemHelper
  # Returns a string for the severity colour.
  def severity_tag_colour(severity)
    colour_map = {
      low: "green",
      medium: "orange",
      high: "red"
    }.with_indifferent_access

    colour_map[severity]
  end
end
