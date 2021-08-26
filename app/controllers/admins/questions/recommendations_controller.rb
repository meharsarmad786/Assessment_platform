module Admins
  module Questions
    class RecommendationsController < Admins::BaseController
      def new
        @recommendation = Recommendation.new
      end
    end
  end
end