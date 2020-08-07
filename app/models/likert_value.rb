class LikertValue < AnswerValue
  # Note that sometimes these differ in their positivity/negativity for example
  # if the question is "Generally speaking men are treated better than women at
  # this organisation", strongly agree would be really bad.
  enum chosen_option: { strongly_disagree: 0, disagree: 1, neutral: 2, agree: 3, strongly_agree: 4 }
  validates_presence_of :chosen_option

  # TODO: These will have free text comments too.

  # Returns an array the response types. This is needed as the chosen_option for
  # a response may be negative or positive based on the question.
  # We use `question.reverse_score` to tell which.
  def self.range
    [:very_negative, :negative, :neutral, :positive, :very_positive]
  end
end
