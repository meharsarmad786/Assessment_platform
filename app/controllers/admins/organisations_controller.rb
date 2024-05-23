class Admins::OrganisationsController < Admins::BaseController
  before_action :set_organisation, except: :index
  before_action :set_students_on_role, only: [:edit, :update, :sync_with_wonde]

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
  def edit; end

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

    # once organisation is updated the new_owner's type changes from
    # :representative to :owner, so we have to check this before update
    new_owner_is_unaccepted_rep = new_owner.unaccepted_rep?

    # if the owner is being updated then make the original owner a permitted viewer before updating the owner.
    ActiveRecord::Base.transaction do
      original_owner.update!(viewable_organisation_id: @organisation.id)
      @organisation.update!(
        owner: new_owner,
        student_surveys_enabled_at: student_surveys_enabled_at,
        **wonde_params,
      )

      if student_surveys_enabled_at.present?
        @organisation.current_assessment.transaction do
          active_student_survey = ActiveSurvey.find_by(respondent_type: :student)

          @organisation.current_assessment.update!(
            student_survey: active_student_survey.survey,
            students_on_role: organisation_params[:students_on_role]&.to_i,
          )
        rescue ActiveRecord::RecordInvalid => e
          @organisation.errors.add(:base, e.message)
          raise ActiveRecord::RecordInvalid
        end
      end

      # if the new owner hasn't accepted to be the representative,
      # we want to confirm their email and resend a password reset intructions email.
      if new_owner_is_unaccepted_rep
        new_owner.confirm
        new_owner.send_reset_password_instructions
      end

      redirect_back(fallback_location: admins_organisations_path, notice: 'Organisation was successfully updated.')
    rescue ActiveRecord::RecordInvalid
      render :edit, status: :unprocessable_entity
    end
  end

  # GET admins/organisations/:id/sync_with_wonde
  # Currently used to sync the organisation with Wonde and retrieve the postcode. Possible to extend.
  def sync_with_wonde
    result = Utilities::SyncWithWonde.new(organisation_params, @organisation).call

    if result[:success]
      redirect_to edit_admins_organisation_path(@organisation), notice: result[:message]
    else
      redirect_back(fallback_location: admins_organisations_path, alert: result[:message])
    end
  end

  private

  def set_organisation
    @organisation = Organisation.find(params[:id])
  end

  def set_students_on_role
    @students_on_role = @organisation.current_assessment.students_on_role
  end

  def student_surveys_enabled_at
    if organisation_params[:student_surveys_enabled] == '1'
      Time.now
    end
  end

  def organisation_params
    params.require(:organisation).permit(
      :owner_id,
      :student_surveys_enabled,
      :students_on_role,
      :wonde_id,
      :wonde_enabled,
      :postcode,
      :local_authority_code,
    )
  end

  # If wonde_enabled is unchecked and the form submitted, then the wonde params are set to nil.
  def wonde_params
    params.require(:organisation).permit(:wonde_id, :wonde_enabled, :postcode).tap do |params|
      if params[:wonde_enabled] == '0'
        params[:wonde_id] = nil
        params[:postcode] = nil
        params[:local_authority_code] = nil
      end
    end
  end
end
