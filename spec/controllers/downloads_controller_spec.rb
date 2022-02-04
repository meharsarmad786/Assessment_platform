require 'rails_helper'

RSpec.describe DownloadsController, type: :controller do
  let(:assessment) { create :assessment, :self_assessment_launched }
  let!(:user) { assessment.organisation.owner }

  shared_examples 'failure' do
    it 'redirects' do
      expect(subject).to be_redirect
    end
  end

  shared_examples 'success' do
    it 'downloads' do
      expect(subject).to_not be_redirect
      expect(response.headers['Content-Type']).to eq 'application/png'
    end
  end

  describe '#official_member' do
    subject { get :official_member, params: { id: assessment.id } }

    context 'with no signed in user' do
      it_behaves_like 'failure'
    end

    context 'with a signed in user' do
      before { sign_in user }
      it_behaves_like 'success'
    end
  end

  { bronze_mover: 60, silver_shaker: 70, gold_groundbreaker: 80 }.each do |grade, mark|
    describe "##{grade}" do
      subject { get grade, params: { id: assessment.id } }

      context 'with no signed in user' do
        it_behaves_like 'failure'
      end

      context 'with a signed in user' do
        before { sign_in user }

        context 'with a signed in user with no mark' do
          it_behaves_like 'failure'
        end

        context 'with a signed in user with the wrong mark' do
          before { assessment.update(mark: mark - 10) }
          it_behaves_like 'failure'
        end

        context 'with a signed in user with the correct mark' do
          before { assessment.update(mark: mark) }
          it_behaves_like 'success'
        end
      end
    end
  end
end
