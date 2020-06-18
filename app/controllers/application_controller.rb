class ApplicationController < ActionController::Base
  before_action :authenticate_with_balrog! if ENV["BALROG"]
end
