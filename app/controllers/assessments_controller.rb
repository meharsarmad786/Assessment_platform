# Responsible for the concept of top level Assessments, which can be launched by
# organisations to collect assessment results from their respresentatives and
# employees, as self-assessments and employee assessments respectively.
class AssessmentsController < ApplicationController
  layout 'application'
  before_action :authenticate_user!
  before_action :find_or_initialize_organisation
  before_action :find_assessment, only: [:show, :launch]

  def new
    @assessment = current_user.owner_of.assessments.new
  end

  def create
    ActiveRecord::Base.transaction do
      @organisation.save!
      @assessment = @organisation.assessments.create!
      if !@assessment.persisted? && !@organisation.persisted?
        raise ActiveRecord::Rollback
      end
    end

    if @assessment.errors.any? || @organisation.errors.any?
      render :new
      return
    end

    if params['location'] == 'yes'
      @organisation.update(has_locations: true)
      redirect_to new_location_path
    else
      @organisation.locations.destroy_all
      redirect_to assessment_path(@assessment)
    end
  end

  # This `show` page corresponds to the final check page, before a user launches
  # their assessment.
  def show
    @locations = @organisation.locations
    @show_representatives = @locations.any? &:temp_representative_name
  end

  # Launch an assessment. If there are any representatives added, creates the users.
  def launch
    @locations = @organisation.locations

    unless @locations.any? &:has_temp_representative
      puts 'hi'
      redirect_to new_self_assessment_path(@assessment) and return
    end

    puts 'here'
    ActiveRecord::Base.transaction do
      @locations.each do |location|
        rep = User.find_or_initialize_by(email: location.temp_representative_email)
        rep.name = location.temp_representative_name

        # TODO: don't set users' password to 'password'! I _think_ this is
        # covered by https://www.pivotaltracker.com/story/show/173332999, so
        # leaving this hack for now.
        unless rep.persisted?
          password = Devise.friendly_token
          rep.reset_password(password, password)
        end

        rep.save!
        location.update!(representative: rep)
      end
    end

    redirect_to root_path, notice: "Successfully launched assessment"

  rescue ActiveRecord::RecordInvalid => e
    Rollbar.error e, message: "Error creating reps for assessment #{@assessment.id}"
    flash.now[:alert] = "Oops, something went wrong. Please try again"
    render :show and return
  end

  private

  def find_assessment
    @assessment = current_user.owner_of.assessments.find params[:id]
  end

  def find_or_initialize_organisation
    @organisation = current_user.owner_of || current_user.build_owner_of
  end
end
