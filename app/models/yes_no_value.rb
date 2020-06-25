class YesNoValue < ApplicationRecord
  enum value: { yes: 0, in_progress: 1, no: 2, dont_know: 3 }
end
