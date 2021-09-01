module Admins
  module Questions
    class RecommendationsController < Admins::BaseController
      before_action :load_question, except: :index

      def index
        @question = Question.includes(:recommendations).find(params[:question_id])
        @recommendations = @question.recommendations
      end

      def new
        @recommendation = @question.recommendations.new
      end

      def create
        @recommendation = @question.recommendations.new(recommendation_params)

        if @recommendation.save
          flash[:notice] = 'Recommendation was successfully created.'
          redirect_to admins_question_recommendations_path(@question)
        else
          flash.now[:alert] = 'Oops, something went wrong. Please try again.'
          render :new
        end
      end

      def edit
        @recommendation = Recommendation.find(params[:id])
      end

      def update
        @recommendation = Recommendation.find(params[:id])
        @recommendations = @question.recommendations

        if @recommendation.update(recommendation_params)
          flash[:notice] = 'Recommendation was successfully updated.'
          redirect_to admins_question_recommendations_path(@question)
        else
          flash.now[:alert] = 'Oops, something went wrong. Please try again.'
          render :edit
        end
      end

      private
      def recommendation_params
        params.require(:recommendation).permit(:title, :body, :category)
      end

      def load_question
        @question = Question.find params[:question_id]
      end
    end
  end
end
