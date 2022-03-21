class Admins::OrganisationsController < Admins::BaseController
  def index
    @organisations = Organisation.all.order(created_at: :desc)

    if params[:q].present?
      @query_params = params[:q].downcase.strip
      @organisations = @organisations.where('name ILIKE ?', "%#{@query_params}%")
    end

    @organisations = @organisations.page(params[:page])
  end
end
