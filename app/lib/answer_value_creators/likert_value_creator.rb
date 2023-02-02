module AnswerValueCreators
  # Public: Creates a LikertValue object for a given answer.
  class LikertValueCreator
    # Public: Initializes the LikertValueCreator.
    #
    # answer_params - The Hash of parameters for the answer.
    # answer       - The Answer object.
    def initialize(answer_params, answer)
      @answer_params = answer_params
      @answer = answer
    end

    # Public: Creates or updates the LikertValue for the answer.
    #
    # Returns a LikertValue object.
    def call
      @answer.answer_value&.destroy
      if @answer_params['value'].present?
        @answer.answer_value = LikertValue.create(chosen_option: @answer_params['value'])
      end
    end
  end
end
