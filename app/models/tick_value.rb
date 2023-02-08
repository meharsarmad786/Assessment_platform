# A TickValue is a set of chosen options for a tick-based question. The set
# of chosen options should be stored as an object where the key is the
# option, and the value is a zero or one, depending on if it was ticked or
# not. We're storing zeros and ones because it simplifies our aggregation
# later (we can sum up all the values)
class TickValue < AnswerValue
  validates_presence_of :options

  # Initialize a TickValue from a question and submitted options.
  #
  # I've spun this out from the controller 'cos it's handy to have in tests.
  def self.from_submitted_options(question, answer_params_options)
    # Convert array into hash of all possible answers. I'm not super fond
    # of this, but I'm gonna keep running with it for now, might be able to
    # make this a bit neater.
    options = question.options.each_with_object({}) do |option, acc|
      acc[option] = answer_params_options&.include?(option) && answer_params_options[option].to_i == 1 ? 1 : 0
    end

    new(options: options)
  end
end
