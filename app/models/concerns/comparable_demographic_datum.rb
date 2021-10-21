# Use this to indicate the class can be compared with other demographic
# datum. Used for shared logic between Group and Row.
#
# Your class must answer to top_percentage and percent_neutral
module ComparableDemographicDatum
  extend ActiveSupport::Concern
  include Comparable

  def <=>(other)
    # Simulate our SQL ordering. Order by top_percentage unless they're
    # identical in which case order by percent_neutral
    if top_percentage == other.top_percentage
      if percent_neutral == other.percent_neutral
        # NOTE: This almost never happens but if the assessment has some
        # weird data, we don't want to error.
        return -1 if display_label.nil?
        return 1 if other.display_label.nil?

        display_label <=> other.display_label
      else
        percent_neutral <=> other.percent_neutral
      end
    else
      top_percentage <=> other.top_percentage
    end
  end
end
