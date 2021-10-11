module ActionPlanItemHelper
  # Returns a string for the severity colour.
  def severity_tag_colour(severity)
    colour_map = {
      low: 'green',
      medium: 'orange',
      high: 'red'
    }.with_indifferent_access

    colour_map[severity]
  end

  # Takes either :severity or :category and returns an array of arrays,
  # which can be used to build dropdowns.
  def option_formatter(column)
    unless [:severity, :category].include? column
      raise '#option_formatter only accepts :severity or :category'
    end
    enum_hash = ActionPlanItem.send(column.to_s.pluralize)
    enum_hash.map { |str, _value| [str.humanize, str] }
  end
end
