require 'rails_helper'

RSpec.describe 'Surveys', type: :request do
  let(:admin) { FactoryBot.create :admin }
  let(:user) { FactoryBot.create :user }
  # Survey names are specified so Factory Bot does not add some special characters to them,
  # which appear as html codes after rendering and break tests :(
  let(:survey) { FactoryBot.create :survey, name: 'Simple survey name' }
  let(:published_survey) { FactoryBot.create :survey, :published, name: 'Published survey name' }

  before do
    sign_in admin
    admin.update(last_otp_at: Time.now)
  end

  describe 'GET #new' do
    it 'should load survey new' do
      get new_admins_survey_path

      expect(response).to have_http_status(:success)
      expect(response.body).not_to include('Publish')
    end
  end

  describe 'POST #create' do
    context 'when given correct params' do
      it 'can create a new survey by save' do
        post admins_surveys_path, :params => {
          survey: {
            name: 'My Survey',
            respondent_type: 'employee',
            organisation_type: 'business',
            demographics_version: 'v1_2020'
          }
        }

        expect(Survey.last.name).to eq('My Survey')
      end

      it 'can create a new survey by save' do
        post admins_surveys_path, :params => {
          survey: {
            name: 'My Survey',
            respondent_type: 'employee',
            organisation_type: 'business',
            demographics_version: 'v1_2020'
          },
          commit: 'Save'
        }

        expect(response).to redirect_to(admins_survey_path(Survey.last))
      end

      it 'cannot publish a new survey by publish' do
        post admins_surveys_path, :params => {
          survey: {
            name: 'My Survey',
            respondent_type: 'employee',
            organisation_type: 'business',
            demographics_version: 'v1_2020'
          },
          commit: 'Publish'
        }
        expect(Survey.last).to be_draft
      end
    end

    context 'when given wrong params' do
      it 'fails to create new survey' do
        post admins_surveys_path, params: {
          survey: {
            name: '',
            respondent_type: 'employee',
            organisation_type: 'business',
            demographics_version: 'v1_2020'
          }
        }
        expect(response.body).to include('Name can&#39;t be blank')
      end

      it 'fails to create new survey' do
        expect {
          post admins_surveys_path, params: {
            survey: {
              name: 'My Survey',
              respondent_type: 'wrong',
              organisation_type: 'business',
              demographics_version: 'v1_2020'
            }
          }
        }.to raise_error(ArgumentError)
      end

      it 'fails to create new survey' do
        expect {
          post admins_surveys_path, params: {
            survey: {
              name: 'My Survey',
              respondent_type: 'employee',
              organisation_type: 'business',
              demographics_version: 'wrong'
            }
          }
        }.to raise_error(ArgumentError)
      end
    end
  end

  describe 'GET #edit' do
    it 'finds the right survey to edit' do
      get edit_admins_survey_path(survey)

      expect(response.body).to include(survey.name)
      expect(response.body).to include('Publish')
    end
  end

  describe 'PATCH #update' do
    context 'when given right params' do
      it 'saves and updates the survey' do
        patch admins_survey_path(survey), params: {
          survey: {
            name: 'New Name'
          }
        }
        survey.reload
        expect(survey.name).to eq('New Name')
      end

      context 'when a survey is valid' do
        let!(:section) { create(:section, :tick, :business_employee, number: 1, survey: survey)}

        it 'can publish the survey' do
          patch admins_survey_path(survey), params: {
            survey: {
              name: survey.name
            },
            commit: 'Publish'
          }

          survey.reload

          expect(survey.draft).to eq(false)
          expect(response).to redirect_to(admins_survey_path(survey))
        end
      end

      it 'cannot unpublish an already published survey' do
        patch admins_survey_path(published_survey), params: {
          survey: {
            name: published_survey.name
          },
          commit: 'Save'
        }

        published_survey.reload

        expect(published_survey.draft).not_to eq(true)
        expect(response).to redirect_to(admins_survey_path(published_survey))
      end
    end

    context 'when given wrong params' do
      it 'fails to create new survey' do
        patch admins_survey_path(survey), params: {
          survey: {
            name: '',
          }
        }

        expect(response.body).to include('Name can&#39;t be blank')
      end
    end
  end

  describe 'GET #show' do
    it 'displays the survey' do
      get admins_survey_path(survey)

      expect(response.body).to include('Your survey currently has no sections.')
      expect(response.body).to include('Business', 'Employee Assessment', 'Draft')
      expect(response.body).to include('Add new section')
    end
  end
end
