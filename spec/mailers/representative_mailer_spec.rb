require "rails_helper"

RSpec.describe RepresentativeMailer, type: :mailer do
  let!(:location) { FactoryBot.create :location, :with_representative }

  describe '#launch_self_assessment' do
    it 'works' do
      email = RepresentativeMailer.launch_self_assessment(location.representative, location.id)

      expect {
        email.deliver_now
      }.to change {
        ActionMailer::Base.deliveries.size
      }.by(1)
    end
  end

end
