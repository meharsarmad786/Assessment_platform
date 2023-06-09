require 'rails_helper'

RSpec.describe Admins::UsersHelper, type: :helper do
  describe '#display_assessment_state' do
    it 'returns the correct string' do
      expect(display_assessment_state(nil)).to be_nil
      expect(display_assessment_state('unpaid')).to eq('Unpaid')
      expect(display_assessment_state('setting_up')).to eq('Setting up')
      expect(display_assessment_state('self_assessment_launched')).to eq('Self assessment launched')
      expect(display_assessment_state('self_assessment_closed')).to eq('Self assessment closed')
      expect(display_assessment_state('employee_assessment_launched')).to eq('Staff Survey launched')
      expect(display_assessment_state('employee_assessment_processed')).to eq('Staff Survey processed')
      expect(display_assessment_state('employee_assessment_closed')).to eq('Staff Survey closed')
      expect(display_assessment_state('student_survey_not_enabled')).to eq('Student survey not enabled')
      expect(display_assessment_state('student_survey_enabled')).to eq('Student survey enabled')
      expect(display_assessment_state('student_survey_launched')).to eq('Student survey launched')
      expect(display_assessment_state('student_survey_closed')).to eq('Student survey closed')
      expect(display_assessment_state('student_survey_processed')).to eq('Both surveys processed')
    end
  end
end
