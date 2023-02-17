require 'rails_helper'

RSpec.describe Survey, type: :model do
  context 'an representative survey' do
    let(:survey) { build :survey, :representative }

    it 'is valid' do
      expect(survey).to be_valid
      expect(survey.draft).to eq(true)
    end
  end

  context 'a student survey' do
    let(:survey) { build :survey, :student }

    it 'is valid' do
      expect(survey).to be_valid
      expect(survey.draft).to eq(true)
    end
  end

  context 'a staff survey' do
    let(:survey) { build :survey, :employee }

    it 'is valid' do
      expect(survey).to be_valid
      expect(survey.draft).to eq(true)
    end

    it 'is not valid without a demographics_version' do
      survey.demographics_version = nil

      expect(survey).not_to be_valid
    end

    describe '#copy!' do
      it 'works' do
        survey.update(draft: false)
        duplicate = survey.copy!

        expect(duplicate.name).to eq("#{survey.name} - (COPY)")
        expect(duplicate.respondent_type).to eq(survey.respondent_type)
        expect(duplicate.demographics_version).to eq(survey.demographics_version)
        expect(duplicate.draft).to eq(true)
      end
    end
  end
end
