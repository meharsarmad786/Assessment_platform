module Admins
  module HasParentQuestion
    extend ActiveSupport::Concern

    included do
      before_action :load_parent_question, only: :new
    end

    private

    def load_parent_question
      return unless params[:parent_question_id].present?

      @parent_question = @section.questions.find params[:parent_question_id]
    end
  end
end
