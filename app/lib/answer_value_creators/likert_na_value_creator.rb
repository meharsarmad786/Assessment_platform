module AnswerValueCreators
  # Public: Creates a LikertNaValue object for a given answer.
  class LikertNaValueCreator
    # Public: Initializes the LikertNaValueCreator.
    #
    # answer_params - The Hash of parameters for the answer.
    # answer       - The Answer object.
    def initialize(answer_params, answer)
      @answer_params = answer_params
      @answer = answer
    end

    # Public: Creates or updates the LikertNaValue for the answer.
    #
    # Returns a LikertNaValue object.
    def call
      @answer.answer_value&.destroy
      if @answer_params['value'].present?
        @answer.answer_value = LikertNaValue.create(chosen_option: @answer_params['value'])
      end
    end
  end
end
