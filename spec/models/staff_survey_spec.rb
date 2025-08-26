require 'rails_helper'

RSpec.describe StaffSurvey, type: :model do
  describe 'new demographics' do
    let(:staff_survey) { create(:staff_survey) }

    describe 'mental health demographics' do
      it 'can set mental health experience' do
        staff_survey.mental_health_experience = :yes
        expect(staff_survey.mental_health_experience).to eq('yes')
      end

      it 'can set mental health conditions as array' do
        staff_survey.mental_health_conditions = ['anxiety', 'depression']
        expect(staff_survey.mental_health_conditions).to eq(['anxiety', 'depression'])
      end
    end

    describe 'neurodiversity demographics' do
      it 'can set neurodiversity experience' do
        staff_survey.neurodiversity_experience = :yes
        expect(staff_survey.neurodiversity_experience).to eq('yes')
      end

      it 'can set neurodiversity conditions as array' do
        staff_survey.neurodiversity_conditions = ['autism', 'adhd']
        expect(staff_survey.neurodiversity_conditions).to eq(['autism', 'adhd'])
      end
    end

    describe 'disability demographics' do
      it 'can set disability status' do
        staff_survey.disability = :yes
        expect(staff_survey.disability).to eq('yes')
      end

      it 'can set disability declared' do
        staff_survey.disability_declared = :yes
        expect(staff_survey.disability_declared).to eq('yes')
      end

      it 'can set identifies disability as' do
        staff_survey.identifies_disability_as = :physical
        expect(staff_survey.identifies_disability_as).to eq('physical')
      end

      it 'can set disability conditions as array' do
        staff_survey.disability_conditions = ['physical', 'sensory']
        expect(staff_survey.disability_conditions).to eq(['physical', 'sensory'])
      end
    end

    describe 'lived care experience' do
      it 'can set lived care experience' do
        staff_survey.lived_care_experience = :yes
        expect(staff_survey.lived_care_experience).to eq('yes')
      end

      it 'can set lived care types as array' do
        staff_survey.lived_care_types = ['foster_care', 'boarding_school']
        expect(staff_survey.lived_care_types).to eq(['foster_care', 'boarding_school'])
      end
    end

    describe 'menopause demographics' do
      it 'can set menopause status' do
        staff_survey.menopause_status = :peri_menopause
        expect(staff_survey.menopause_status).to eq('peri_menopause')
      end

      it 'can set menopause support needed' do
        staff_survey.menopause_support_needed = :yes
        expect(staff_survey.menopause_support_needed).to eq('yes')
      end
    end

    describe 'pregnancy status' do
      it 'can set pregnancy status' do
        staff_survey.pregnancy_status = :yes
        expect(staff_survey.pregnancy_status).to eq('yes')
      end
    end

    describe 'caring responsibilities' do
      it 'can set caring responsibilities as array' do
        staff_survey.caring_responsibilities = ['children', 'adult']
        expect(staff_survey.caring_responsibilities).to eq(['children', 'adult'])
      end
    end

    describe 'nationality and languages' do
      it 'can set nationality' do
        staff_survey.nationality = 'British'
        expect(staff_survey.nationality).to eq('British')
      end

      it 'can set languages spoken as array' do
        staff_survey.languages_spoken = ['English', 'Spanish']
        expect(staff_survey.languages_spoken).to eq(['English', 'Spanish'])
      end
    end

    describe 'migration background' do
      it 'can set migration background' do
        staff_survey.migration_background = :yes
        expect(staff_survey.migration_background).to eq('yes')
      end

      it 'can set migration type' do
        staff_survey.migration_type = :first_generation
        expect(staff_survey.migration_type).to eq('first_generation')
      end
    end
  end
end 