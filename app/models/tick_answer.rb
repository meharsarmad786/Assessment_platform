class TickAnswer < AnswerValue
  belongs_to :answer

  validates_presence_of :options
end
