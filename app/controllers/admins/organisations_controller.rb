class Admins::OrganisationsController < Admins::BaseController
  before_action :set_organisation, except: :index

  # GET admins/organisations
  def index
    @organisations = Organisation.includes(:owner).all.order(created_at: :desc)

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
  # Currently used for updating the organisation owner. Possible to extend.
  def update
    original_owner = @organisation.owner
    new_owner = @organisation.users.find_by(id: organisation_params[:owner_id])

    unless new_owner.present?
      @organisation.errors.add(:base, 'New owner not found')
      return render :edit, status: :unprocessable_entity
    end

    # check that the new owner is not a permitted viewer of another organisation
    if new_owner.viewable_organisation.present? && new_owner.viewable_organisation != @organisation
      @organisation.errors.add(:base, 'This user cannot become an owner of this organisation. Please contact Pixie Labs support.')
      return render :edit, status: :unprocessable_entity
    end

    # if the owner is being updated then make the original owner a permitted viewer before updating the owner.
    if original_owner.update!(viewable_organisation_id: @organisation.id) && @organisation.update!(owner_id: new_owner.id)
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
    params.require(:organisation).permit(:owner_id)
  end
end
