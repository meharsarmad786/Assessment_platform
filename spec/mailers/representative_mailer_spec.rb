require "rails_helper"

RSpec.describe RepresentativeMailer, type: :mailer do
  let!(:location) { FactoryBot.create :location, :with_representative }

  describe '#launch_self_assessment' do
    it 'works' do
      email = RepresentativeMailer.launch_self_assessment(location.representative.id, location.id, token: nil)

      expect {
        email.deliver_now
      }.to change {
        ActionMailer::Base.deliveries.size
      }.by(1)
    end

    it 'works with a token too' do
      email = RepresentativeMailer.launch_self_assessment(location.representative.id, location.id, token: 'asdf')

      expect {
        email.deliver_now
      }.to change {
        ActionMailer::Base.deliveries.size
      }.by(1)
    end
  end

end
