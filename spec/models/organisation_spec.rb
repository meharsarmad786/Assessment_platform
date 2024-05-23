require 'rails_helper'

RSpec.describe Organisation, type: :model do
  subject { FactoryBot.build :organisation }

  it do
    is_expected.to validate_uniqueness_of(:wonde_id).with_message(
      I18n.t('activerecord.errors.models.organisation.attributes.wonde_id.uniqueness'),
    ).allow_blank
  end

  context 'when wonde_enabled? is true' do
    subject { FactoryBot.build :organisation, :with_wonde_enabled }

    it { is_expected.to validate_presence_of(:wonde_id) }
  end

  context 'when wonde_enabled? is false' do
    subject { FactoryBot.build :organisation }

    it { is_expected.not_to validate_presence_of(:wonde_id) }
  end

  context 'a school' do
    let(:school) { FactoryBot.build :organisation }

    it 'is valid' do
      expect(school).to be_valid
    end

    it 'is not a mat' do
      expect(school.mat?).to be false
    end

    it 'does not have student_surveys_enabled?' do
      expect(school.student_surveys_enabled?).to be false
    end
  end

  context 'a multi academy trust' do
    let(:multi_academy_trust) { FactoryBot.build :organisation, :multi_academy_trust }

    it 'is valid' do
      expect(multi_academy_trust).to be_valid
    end

    it 'is a mat' do
      expect(multi_academy_trust.mat?).to be true
    end

    it 'does not have student_surveys_enabled?' do
      expect(multi_academy_trust.student_surveys_enabled?).to be false
    end
  end

  context 'with student surveys enabled' do
    school_with_student_surveys = FactoryBot.build :organisation, :with_student_surveys_enabled

    it 'is valid' do
      expect(school_with_student_surveys).to be_valid
    end

    it 'has student_surveys_enabled?' do
      expect(school_with_student_surveys.student_surveys_enabled?).to be true
    end
  end
end
