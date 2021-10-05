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
        label <=> other.label
      else
        percent_neutral <=> other.percent_neutral
      end
    else
      top_percentage <=> other.top_percentage
    end
  end
end
