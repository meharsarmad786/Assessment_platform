module Admins
  module Questions
    class RecommendationsController < Admins::BaseController
      before_action :load_question, except: :index

      def index
        @question = Question.includes(:recommendations).find(params[:question_id])
        @recommendations = @question.recommendations.order(position: :asc)
      end

      def new
        @recommendation = @question.recommendations.new
        @recommendation.position = (@question.recommendations.maximum(:position) || 0) + 1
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

        if @recommendation.update(recommendation_params)
          flash[:notice] = 'Recommendation was successfully updated.'
          redirect_to admins_question_recommendations_path(@question)
        else
          flash.now[:alert] = 'Oops, something went wrong. Please try again.'
          render :edit
        end
      end

      def destroy
        recommendation = Recommendation.find(params[:id])

        if recommendation.destroy
          flash[:notice] = "Recommendation deleted."
        else
          flash[:alert] = "Couldn't delete recommendation. #{recommendation.errors.full_messages.to_sentence}"
        end
        redirect_to admins_question_recommendations_path(@question)
      end

      private
      def recommendation_params
        params.require(:recommendation).permit(
          :title, :body, :category, :position
        )
      end

      def load_question
        @question = Question.find params[:question_id]
      end
    end
  end
end
