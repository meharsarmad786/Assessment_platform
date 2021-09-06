module Admins::Questions::RecommendationsHelper
  def tag_colour(category)
    colour_map = {
      collaboration: "blue",
      communication: "pink",
      education: "green",
      practice_and_policy: "yellow"
    }.with_indifferent_access

    colour_map[category]
  end
end