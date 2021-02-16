require 'rails_helper'

RSpec.describe 'Viewing dashboard as a viewer', type: :feature do
  let(:organisation) { create :organisation, :complete_with_info }
  let(:viewer) do
    create(
      :user,
      :confirmed,
      :with_otp_enabled,
      viewable_organisation_id: organisation.id
    )
  end

  it 'requires otp' do
    sign_in viewer
    visit '/'
    expect(page).to_not have_text 'Your Dashboard'
  end

  context 'with otp' do
    it "shows a message if no assessment has been started" do
      sign_in_and_otp viewer
      visit '/'
      expect(page).to have_text 'no assessment'
    end

    context 'with an assessment' do
      let!(:assessment) do
        create :assessment, :self_assessment_launched, organisation: organisation
      end

      before do
        sign_in_and_otp viewer
        visit '/'
      end

      context 'before the self assessment is complete' do
        it 'shows the sample results' do
          expect(page).to have_text 'Your results will appear here once you '\
                                    'have closed the assessments'
          expect(page).to have_text 'Your results will appear here once you '\
                                    'have completed your assessments'
        end
      end

      context 'when a self assessment is complete' do
        let!(:self_assessment) { create :self_assessment }
        let!(:submission) do
          create :submission,
                 :submitted,
                 result: self_assessment,
                 assessment: assessment,
                 result_type: 'SelfAssessment'
        end
        let!(:answer) { create :answer, :progress, submission: submission }

        before do
          answer.submission.update submitted_at: Time.now
          assessment.transition_to! :self_assessment_closed
          visit '/'
        end

        it 'shows the self assessment and the employee assessment placeholder' do
          expect(page).to have_text 'Your results will appear here once you have '\
                                    'closed the assessments'
          expect(page).to have_text 'Here are your Self Assessment results'
        end

        context 'when the self-assessment was for a location the viewer represents' do
          let(:location) { create :location, organisation: organisation, representative: viewer }
          before do
            self_assessment.update! user: viewer
            submission.update! location: location
          end

          # Catching a regression where reps that are viewers couldn't see the results
          it 'shows the results still' do
            visit '/'
            expect(page).to have_text 'Here are your Self Assessment results'
          end

          # Regression test; employee assessments were wrongly being used to
          # decide whether to show a rep the CTA to complete their assessment
          context "with an incomplete employee assessment for the rep's location" do
            let!(:employee_assessment) { create :employee_assessment }

            before do
              assessment.transition_to! :employee_assessment_launched
              employee_assessment.submission.update(assessment: assessment, location: viewer.representative_for.first)
            end

            it 'shows the results' do
              visit '/'
              expect(page).to have_text 'Here are your Self Assessment results'
            end
          end
        end

        context 'when employee results are processed' do
          before do
            assessment.transition_to! :employee_assessment_launched
            assessment.transition_to! :employee_assessment_closed
            assessment.transition_to! :employee_assessment_processed
            visit '/'
          end

          it 'shows the self assessment and the employee assessment' do
            expect(page).to have_text 'Here are your employee results'
            expect(page).to have_text 'Here are your Self Assessment results'
          end
        end
      end
    end
  end
end
