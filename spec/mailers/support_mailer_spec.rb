require 'rails_helper'

RSpec.describe SupportMailer, type: :mailer do
  let(:org) { create :organisation }

  describe '#request_demographic_data' do
    let(:email) { described_class.request_demographic_data(org.id) }

    it 'works' do
      expect {
        email.deliver_now
      }.to change {
        ActionMailer::Base.deliveries.size
      }.by(1)
    end
  end

  describe '#request_student_survey' do
    let(:email) { described_class.request_student_survey(org.id) }

    it 'works' do
      expect {
        email.deliver_now
      }.to change {
        ActionMailer::Base.deliveries.size
      }.by(1)
    end
  end
end
