class LikertNaValue < AnswerValue
  # Note that sometimes these differ in their positivity/negativity for example
  # if the question is "Generally speaking men are treated better than women at
  # this organisation", strongly agree would be really bad.
  enum chosen_option: { strongly_disagree: 0, disagree: 1, neutral: 2, agree: 3, strongly_agree: 4, na: 5 }
  validates_presence_of :chosen_option

  # TODO: These will have free text comments too.
end
