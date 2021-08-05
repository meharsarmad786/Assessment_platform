require 'rails_helper'

RSpec.describe 'Surveys', type: :request do
  let(:admin) { FactoryBot.create :admin }
  let(:survey) { FactoryBot.create :survey, name: 'Name' }
  let(:section) { FactoryBot.create :section, survey: survey, title: 'Section title' }

  before do
    sign_in admin
    admin.update(last_otp_at: Time.now)
  end

  describe 'GET #new' do
    it 'should load section new' do
      get new_admins_survey_section_path(survey)

      expect(response).to have_http_status(:success)
    end
  end

  describe 'POST #create' do
    context 'when given correct params' do
      it 'can create a new section' do
        post admins_survey_sections_path(survey), :params => { 
          section: {
            title: 'My Section',
            lead: 'Heading for employees',
            duration: '1',
            number: '1'
          },
          survey_id: survey.id,
          commit: 'Save'
        }

        expect(response).to redirect_to(admins_survey_path(survey))
        follow_redirect!
        expect(response.body).to include(survey.sections.last.title)
      end
    end

    context 'when given wrong params' do
      it 'fails to create new survey without a title, lead, and when duration is not a number' do
        post admins_survey_sections_path(survey), :params => { 
          section: {
            title: '',
            lead: '',
            duration: 'fff',
            number: 'fff'
          },
          survey_id: survey.id,
          commit: 'Save'
        }
        p response.body
        expect(response.body).to include('Title can&#39;t be blank')
        expect(response.body).to include('Lead can&#39;t be blank')
        expect(response.body).to include('Duration is not a number')
        expect(response.body).to include('Number is not a number')
      end

      describe 'with an already existing section with number = 1' do
        let!(:section) { FactoryBot.create :section, survey: survey }
        it 'fails to create new survey without a lead' do
          post admins_survey_sections_path(survey), :params => { 
            section: {
              title: 'Section 001',
              lead: 'Hello',
              duration: '1',
              number: '1'
            },
            survey_id: survey.id,
            commit: 'Save'
          }

          expect(response.body).to include('Number has already been taken')
        end
      end
    end
  end

  describe 'GET #edit' do
    it 'finds the right section to edit' do
      get edit_admins_survey_section_path(survey, section)

      expect(response.body).to include(section.title)
    end
  end
end