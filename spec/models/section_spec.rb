require 'rails_helper'

RSpec.describe Section, type: :model do
  let(:student_section) { create :section, :student }
  let(:representative_section) { create :section, :representative }
  let(:employee_section) { create :section, :employee }

  it 'is valid' do
    expect(student_section).to be_valid
  end

  it 'returns sections for different survey types' do
    expect(Section.student).to include(student_section)
    expect(Section.student).not_to include(representative_section)
    expect(Section.student).not_to include(employee_section)

    expect(Section.representative).to include(representative_section)
    expect(Section.representative).not_to include(student_section)
    expect(Section.representative).not_to include(employee_section)

    expect(Section.employee).to include(employee_section)
    expect(Section.employee).not_to include(student_section)
    expect(Section.employee).not_to include(representative_section)
  end

  describe '#copy_to' do
    it 'works' do
      new_survey = create :survey
      duplicate = student_section.copy_to(new_survey)

      expect(duplicate.title).to eq(student_section.title)
      expect(duplicate.survey).to eq(new_survey)
      expect(duplicate.survey).not_to eq(student_section.survey)
    end
  end
end
