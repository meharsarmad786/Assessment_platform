class LikertValue < ApplicationRecord
  enum options: { strongly_disagree: 0, disagree: 1, neutral: 2, agree: 3, strongly_agree: 4 }
end
