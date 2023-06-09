module AnswerValueCreators
  # Public: Creates a TickValue object for a given answer.
  class TickValueCreator
    # Public: Initializes the TickValue
    #
    # question     - The Question object.
    # answer_params - A Hash with 'options' key containing selected options for the question.
    # answer       - The Answer object.
    def initialize(question, answer_params, answer)
      @question = question
      @answer_params = answer_params
      @answer = answer
    end

    # Public: Calls the from_submitted_options method to create a TickValue object, then
    #         destroys the previous answer_value and assigns the new value to the answer.
    def call
      # Always delete the existing answer, because an empty submission means
      # nothing is checked, that counts as an answer. TODO we might not be
      # happy with this fact, but solving right now is out of scope.
      @answer.answer_value&.destroy
      answer_value = TickValue.from_submitted_options(@question, @answer_params['options'])
      @answer.answer_value = answer_value
    end
  end
end
