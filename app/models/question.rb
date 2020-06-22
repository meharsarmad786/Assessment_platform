class Question < ApplicationRecord
  belongs_to :section
  enum response_type: { lickert: 0, boolean: 1, tick: 2 }
end
