require 'rails_helper'

RSpec.describe AssessmentsController do
  context 'an assessment in setup phase' do
    let!(:assessment) { create :assessment, :setting_up }
    let!(:user) { assessment.organisation.owner }

    before do
      sign_in user
    end

    context '#start' do
      it 'works for multi academy trust with no locations' do
        organisation = assessment.organisation
        organisation.update(permitted_domains: 'original.com', organisation_type: 'school', school_type: 'multi_academy_trust')

        get :start, params: { id: assessment.id }
        expect(response).to redirect_to(edit_location_path(assessment))
      end

      it 'works for multi academy trust with locations' do
        organisation = assessment.organisation
        organisation.update(permitted_domains: 'original.com', organisation_type: 'school', school_type: 'multi_academy_trust')
        FactoryBot.create :location, :with_temp_rep, assessment: assessment

        get :start, params: { id: assessment.id }
        expect(response).to redirect_to(assessment_path(assessment))
      end

      it 'works for a school' do
        organisation = assessment.organisation
        organisation.update(organisation_type: 'school', school_type: 'state_school')

        get :start, params: { id: assessment.id }
        expect(response).to redirect_to(assessment_path(assessment))
      end

      it 'works for a business' do
        get :start, params: { id: assessment.id }
        expect(response).to redirect_to(edit_assessment_path(assessment))
      end
    end

    context '#update' do
      before do
        allow_any_instance_of(Organisation).to receive(:valid?).and_return false
      end

      it 'shows an error when something goes wrong' do
        patch :update, params: { id: assessment.id, organisation: { has_locations: false, has_departments: false } }
        expect(flash.now[:alert]).to include('Something went wrong')
      end
    end

    context 'with locations' do
      let!(:location) { FactoryBot.create :location, :with_temp_rep, assessment: assessment }

      context 'launching an assessment' do
        it 'creates the reps' do
          expect { post :launch, params: { id: assessment.id } }.to change { User.count }.by(1)
        end

        it 'sends the rep an email' do
          expect { post :launch, params: { id: assessment.id } }.to change { ActionMailer::Base.deliveries.size }.by(1)
        end

        context 'if the rep is the organisation owner' do
          before do
            location.update!(temp_representative_email: user.email)
          end

          it 'does not send an email' do
            expect { post :launch, params: { id: assessment.id } }.to change { ActionMailer::Base.deliveries.size }.by(0)
          end
        end
      end

      context 'if something goes wrong saving locations' do
        before do
          allow_any_instance_of(Location)
            .to receive(:update!)
            .and_raise(ActiveRecord::RecordInvalid)
        end

        it 'shows an error' do
          post :launch, params: { id: assessment.id }
          expect(flash.now[:alert]).to include('Record invalid')
        end
      end
    end
  end

  context '#close_employee_assessments' do
    let!(:employee_assessment) do
      create(:employee_assessment, {
        gender: :man,
        sex: :man,
        ethnic_group: :white_british,
        sexuality: :heterosexual,
        religion: :christian,
        parental_status: :parent,
        disability: :no,
        belief_in_equal_opportunities: :yes
      })
    end
    let!(:assessment) { create :assessment, :employee_assessment_launched }
    let!(:user) { assessment.organisation.owner }

    before do
      employee_assessment.submission.update!(assessment: assessment)
      sign_in user
    end

    it 'nils all the demographic data for the employee_assessments' do
      expect do
        Sidekiq::Testing.inline! do
          post :close_employee_assessments, params: { id: assessment.id }
        end
        employee_assessment.reload
      end.to change { employee_assessment.gender }.from('man').to(nil)
        .and change { employee_assessment.sex }.from('man').to(nil)
        .and change { employee_assessment.ethnic_group }.from('white_british').to(nil)
        .and change { employee_assessment.sexuality }.from('heterosexual').to(nil)
        .and change { employee_assessment.religion }.from('christian').to(nil)
        .and change { employee_assessment.parental_status }.from('parent').to(nil)
        .and change { employee_assessment.disability }.from('no').to(nil)
        .and change { employee_assessment.belief_in_equal_opportunities }.from('yes').to(nil)
    end
  end
end
