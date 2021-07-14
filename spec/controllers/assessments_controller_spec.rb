require 'rails_helper'

RSpec.describe AssessmentsController do
  context 'an assessment in setup phase' do
    let!(:assessment) { create :assessment, :setting_up, :with_surveys }
    let!(:user) { assessment.organisation.owner }

    before do
      sign_in user
    end

    context '#update' do
      before do
        allow_any_instance_of(Organisation).to receive(:valid?).and_return false
      end

      it 'shows an error when something goes wrong' do
        patch :update, params: { id: assessment.id, organisation: {has_locations: false, has_departments: false} }
        expect(flash.now[:alert]).to include('Something went wrong')
      end
    end

    context 'with locations' do
      let!(:location) { FactoryBot.create :location, :with_temp_rep, organisation: assessment.organisation }

      context 'launching an assessment' do
        it "creates the reps" do
          expect {
            post :launch, params: { id: assessment.id }
          }.to change{ User.count }.by(1)
        end

        it 'sends the rep an email' do
          expect {
            post :launch, params: { id: assessment.id }
          }.to change{ ActionMailer::Base.deliveries.size }.by(1)
        end

        context 'if the rep is the organisation owner' do
          before do
            location.update!(temp_representative_email: user.email)
          end

          it 'does not send an email' do
            expect {
              post :launch, params: { id: assessment.id }
            }.to change{ ActionMailer::Base.deliveries.size }.by(0)
          end
        end
      end

      context 'if something goes wrong saving locations' do
        before do
          allow_any_instance_of(Location).
            to receive(:update!).
            and_raise(ActiveRecord::RecordInvalid)
        end

        it 'shows an error' do
          post :launch, params: { id: assessment.id }
          expect(flash.now[:alert]).to include('something went wrong')
        end
      end
    end
  end

  context '#close_employee_assessments' do
    let!(:employee_assessment) {
      create(:employee_assessment, {
        gender: :man,
        sex: :male,
        ethnic_group: :white_british,
        sexuality: :heterosexual,
        religion: :christian,
        parental_status: :parent,
        disability: :no,
        belief_in_equal_opportunities: :yes
      })
    }
    let!(:assessment) { create :assessment, :employee_assessment_launched, :with_surveys }
    let!(:user) { assessment.organisation.owner }

    before do
      employee_assessment.submission.update!(assessment: assessment)
      sign_in user
    end

    it 'nils all the demographic data for the employee_assessments' do
      expect {
        Sidekiq::Testing.inline! {
          post :close_employee_assessments, params: { id: assessment.id }
        }
        employee_assessment.reload
      }.to change { employee_assessment.gender }.from('man').to(nil)
        .and change { employee_assessment.sex }.from('male').to(nil)
        .and change { employee_assessment.ethnic_group }.from('white_british').to(nil)
        .and change { employee_assessment.sexuality }.from('heterosexual').to(nil)
        .and change { employee_assessment.religion }.from('christian').to(nil)
        .and change { employee_assessment.parental_status }.from('parent').to(nil)
        .and change { employee_assessment.disability }.from('no').to(nil)
        .and change { employee_assessment.belief_in_equal_opportunities }.from('yes').to(nil)
    end
  end
end
