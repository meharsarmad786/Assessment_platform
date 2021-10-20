# Responsible for adding representatives to an assessment.
class Assessments::RepresentativesController < ApplicationController
  before_action :authenticate_user!
  before_action :find_assessment, :find_organisation, :find_locations, :check_if_representatives_added
  before_action :ensure_assessment_is_paid!

  def new
    render "new_#{@organisation.organisation_type}"
  end

  def create
    unless params[:representatives].present?
      flash.now[:alert] = 'Please choose whether you would like to add representatives to help fill out your Self Assessment'

      render "new_#{@organisation.organisation_type}"
      return
    end

    # Shortcut to the final check; if any reps were previously added, clear them
    # off.
    if params[:representatives] == 'no'
      @locations.each do |location|
        location.update(temp_representative_name: nil, temp_representative_email: nil)
      end
      redirect_to assessment_path(@assessment)
      return
    end

    if params[:representatives] == 'yes'
      params[:locations].each do |id, rep|
        location = @locations.find(id)
        name = rep['name']
        email = rep['email']

        existing_user = User.find_by(email: rep['email'])
        if existing_user.present? && existing_user.assoc_with_another_org?(@organisation)
          flash.now[:alert] = "#{rep["email"]} is associated with another organisation."
          render "new_#{@organisation.organisation_type}"
          return
        end

        # Set the temporary names and emails, we'll create the users once the
        # assessment is launched.
        location.update(temp_representative_name: name, temp_representative_email: email)

        next unless @organisation.school_type == 'multi_academy_trust'

        parsed_email = Mail::Address.new(email)
        unless @organisation.permitted_domains.include? parsed_email.domain
          @organisation.permitted_domains += ",#{parsed_email.domain}"
        end
      end

      @organisation.save! if @organisation.school_type == 'multi_academy_trust'

      if @locations.reload.all?(&:has_temp_representative?)
        # All is well, go to final check.
        redirect_to assessment_path(@assessment)
      else
        flash.now[:alert] = 'Please provide the name and email of one representive for each location'
        render "new_#{@organisation.organisation_type}"
      end
    end
  end

  private

  def check_if_representatives_added
    @representatives_added = @locations.any?(&:has_temp_representative?)
  end

  def find_assessment
    @assessment = current_user.owner_of.assessments.find params[:assessment_id]
  end

  def find_organisation
    @organisation = current_user.owner_of
  end

  def find_locations
    @locations = @assessment.locations.includes(:representative)
  end
end
