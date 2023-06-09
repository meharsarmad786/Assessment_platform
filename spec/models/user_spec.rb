require 'rails_helper'

RSpec.describe User, type: :model do
  let(:user) { build :user, id: 1 }

  it 'is valid' do
    expect(user).to be_valid
  end

  it 'requires an email' do
    user.email = nil
    expect(user).to_not be_valid
  end

  describe '#mixpanel_user_id' do
    it 'is the user id' do
      expect(user.mixpanel_user_id).to eq('user-1')
    end
  end

  context 'when user is an owner' do
    let(:organisation) { build :organisation }
    let(:user) { build(:user, owner_of: organisation) }

    describe '#owner?' do
      it 'is true' do
        expect(user.owner?).to be_truthy
      end
    end

    describe '#mixpanel_user_role' do
      it 'is owner' do
        expect(user.mixpanel_user_role).to eq('Owner')
      end
    end
  end

  context 'when user is a champion' do
    let(:location) { create(:location, :with_representative) }
    let(:user) { location.representative }

    describe '#owner?' do
      it 'is false' do
        expect(user.owner?).to be_falsey
      end
    end

    describe '#mixpanel_user_role' do
      it 'is representative' do
        expect(user.mixpanel_user_role).to eq('Representative')
      end
    end
  end

  context 'when user is a permitted viewer' do
    let(:organisation) { build :organisation }
    let(:user) { build(:user, viewable_organisation: organisation) }

    describe '#owner?' do
      it 'is false' do
        expect(user.owner?).to be_falsey
      end
    end

    describe '#mixpanel_user_role' do
      it 'is viewer' do
        expect(user.mixpanel_user_role).to eq('Viewer')
      end
    end
  end
end
