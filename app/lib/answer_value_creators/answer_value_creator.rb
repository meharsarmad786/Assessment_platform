module AnswerValueCreators
  # Public: Creates an AnswerValue object for a given answer, based on its question's response type.
  class AnswerValueCreator
    # Public: Initializes the AnswerValueCreator.
    #
    # question     - The Question object that the answer belongs to.
    # answer_params - The Hash of parameters for the answer.
    # answer       - The Answer object.
    def initialize(question, answer_params, answer)
      @question = question
      @answer_params = answer_params
      @answer = answer
    end

    # Public: Delegates creation of the correct type of AnswerValue for the question answer submitted.
    # E.g. for a Likert question, it creates the LikertValue, for a Tick question, it creates
    # the TickValue, etc.
    #
    # Returns the created AnswerValue object.
    def call
      case @question.response_type
      when 'likert'
        LikertValueCreator.new(@answer_params, @answer).call
      when 'likert_na'
        LikertNaValueCreator.new(@answer_params, @answer).call
      when 'tick'
        TickValueCreator.new(@question, @answer_params, @answer).call
      end
    end
  end
end
