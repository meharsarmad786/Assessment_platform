require "rails_helper"
# require 'io/console'
Rails.application.load_tasks

RSpec.describe "user.rake" do
  context "skip_stripe" do
    let(:user) { FactoryBot.create :user, :confirmed }
    let!(:organisation) { FactoryBot.create :organisation, owner: user }
    let!(:assessment) { FactoryBot.create :assessment, organisation: organisation }

    it "transitions assessment to :setting_up" do
      allow(STDIN).to receive(:gets).and_return(user.email)
      expect{ Rake::Task["user:skip_stripe"].invoke }
        .to change{ assessment.reload.state_machine.current_state }.from('unpaid').to('setting_up')
    end
  end
end
