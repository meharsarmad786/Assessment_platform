class Admins::OrganisationsController < Admins::BaseController
  before_action :set_organisation, except: :index

  # GET admins/organisations
  def index
    @organisations = Organisation.all.order(created_at: :desc)

    if params[:q].present?
      @query_params = params[:q].downcase.strip
      @organisations = @organisations.where('name ILIKE ?', "%#{@query_params}%")
    end

    @organisations = @organisations.page(params[:page])
  end

  # GET admins/organisations/:id/edit
  def edit
  end

  # PATCH/PUT admins/organisations/:id
  def update
    if @organisation.update(organisation_params)
      redirect_to admins_organisations_path, notice: 'Organisation was successfully updated.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def set_organisation
    @organisation = Organisation.find(params[:id])
  end

  def organisation_params
    params.require(:organisation).permit(:owner)
  end
end
