module Admins::Questions::RecommendationsHelper
  # Returns a string for the category colour.
  def category_tag_colour(category)
    colour_map = {
      collaboration: "blue",
      communication: "pink",
      education: "green",
      practice_and_policy: "yellow"
    }.with_indifferent_access

    colour_map[category]
  end

  # Returns a string for the category border colour.
  # Note: we can't interpolate from the #category_tag_colour method because we need
  # the classes in full so that the Tailwind JIT compiler knows to include them.
  def category_border_colour(category)
    colour_map = {
      collaboration: "border-blue-light-pastel",
      communication: "border-pink",
      education: "border-green",
      practice_and_policy: "border-yellow-light"
    }.with_indifferent_access

    colour_map[category]
  end
end
