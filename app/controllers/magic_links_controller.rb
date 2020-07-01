# Directs behaviour for creating a magic link which employees can use to
# complete their assessment.
class MagicLinksController < ApplicationController
  def new; end

  def create
    # TODO:
    # 1. Create a magic link.
    # 2. Email link to employee
    # 3. Show them a notice to check their email.
  end

  def magic_link_params
    params.require(:employee_email)
  end
end
