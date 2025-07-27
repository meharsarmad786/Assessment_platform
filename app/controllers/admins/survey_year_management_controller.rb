class Admins::SurveyYearManagementController < Admins::BaseController
  def index
    @current_active_surveys = ActiveSurvey.includes(:survey).all
    @all_surveys = Survey.all.order(created_at: :desc)
  end

  def duplicate_for_new_year
    target_year = params[:target_year]&.to_i || (Date.current.year + 1)
    
    begin
      new_surveys = Utilities::SurveyYearTransition.call(target_year)
      
      flash[:notice] = "Successfully duplicated #{new_surveys.count} surveys for #{target_year}/#{target_year + 1}"
      redirect_to admins_survey_year_management_index_path
      
    rescue => e
      flash[:alert] = "Error duplicating surveys: #{e.message}"
      redirect_to admins_survey_year_management_index_path
    end
  end

  def activate_surveys
    survey_ids = params[:survey_ids] || []
    
    if survey_ids.empty?
      flash[:alert] = "Please select at least one survey to activate"
      redirect_to admins_survey_year_management_index_path
      return
    end
    
    ActiveRecord::Base.transaction do
      # Deactivate all current active surveys
      ActiveSurvey.destroy_all
      
      # Activate the selected surveys
      survey_ids.each do |survey_id|
        survey = Survey.find(survey_id)
        ActiveSurvey.create!(
          survey: survey,
          respondent_type: survey.respondent_type
        )
      end
    end
    
    flash[:notice] = "Successfully activated #{survey_ids.count} surveys"
    redirect_to admins_survey_year_management_index_path
    
  rescue => e
    flash[:alert] = "Error activating surveys: #{e.message}"
    redirect_to admins_survey_year_management_index_path
  end

  def destroy
    survey = Survey.find(params[:id])
    
    # Check if this survey is currently active
    is_active = ActiveSurvey.exists?(survey: survey)
    
    # Check if survey is being used by any assessments
    if survey.assessment_surveys.any?
      flash[:alert] = "Cannot delete survey '#{survey.name}' because it is being used by existing assessments."
      redirect_to admins_survey_year_management_index_path
      return
    end
    
    # Check if survey has any submissions
    if survey.questions.joins(:answers).any?
      flash[:alert] = "Cannot delete survey '#{survey.name}' because it has existing responses."
      redirect_to admins_survey_year_management_index_path
      return
    end
    
    begin
      survey.destroy
      
      if is_active
        flash[:notice] = "Survey '#{survey.name}' has been deleted. Note: This survey was active and has been deactivated."
      else
        flash[:notice] = "Survey '#{survey.name}' has been deleted."
      end
      
    rescue => e
      flash[:alert] = "Error deleting survey: #{e.message}"
    end
    
    redirect_to admins_survey_year_management_index_path
  end
end 