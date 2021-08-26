module Admins
  module Questions
    class RecommendationsController < Admins::BaseController
      before_action :load_question
      def new
        @recommendation = Recommendation.new
      end
      
      private
      def load_question
        if params[:tick_question_id]
          @question = Question.find params[:tick_question_id]
        else
          @question = Question.find params[:likert_question_id]
        end
      end
    end
  end
end