# A TickAnswer is a set of chosen options for a tick-based question. The set
# of chosen options should be stored as an object where the key is the
# option, and the value is a zero or one, depending on if it was ticked or
# not. We're storing zeros and ones because it simplifies our aggregation
# later (we can sum up all the values)
class TickAnswer < AnswerValue
  belongs_to :answer

  validates_presence_of :options
end
