# TODO: We will want to namespace this into self-assessments/representatives
# once we've finalised what that namespace is. 
class ResultsController < ApplicationController

  def show
    @sections = Section.
      where(survey: :representative).
      includes(:questions).
      order(:number)
  end

end
