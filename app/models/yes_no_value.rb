class YesNoValue < ApplicationRecord
  enum options: { yes: 0, in_progress: 1, no: 2, dont_know: 3 }
end
