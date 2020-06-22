class ResultsController < ApplicationController

  def show
    @sections = Section.all.includes(:questions).order(:number)
  end

end
