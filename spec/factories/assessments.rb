FactoryBot.define do
  factory :assessment do
    organisation

    num_of_respondents { 1000 }
    gender_pay_gap { 10 }
    female_led { true }
    equal_leadership { true }
    equal_management { true }
    students_on_role { 10 }
    full_time_staff { 2 }
    part_time_staff { 2 }
    focusing_on_whole_setting { true }
    cluster_is_using_gec { true }
    existing_equalities_policy { false }
    age_phase { 'All through' }

    # An assessment must have surveys associated with it at the point of
    # creation.
    before(:create) do |assessment, _|
      assessment.representative_survey ||= FactoryBot.create :survey, :representative
      assessment.employee_survey ||= FactoryBot.create :survey, :employee
      assessment.student_survey ||= FactoryBot.create :survey, :student
    end

    trait :with_student_survey do
      before(:create) do |assessment, _|
        assessment.student_survey ||= FactoryBot.create :survey, :student
      end
    end

    # Once assessments have been paid for, they are in setting up mode.
    trait :setting_up do
      after(:create) do |assessment, _|
        assessment.transition_to! :setting_up
      end
    end

    trait :self_assessment_launched do
      after(:create) do |assessment, _|
        assessment.transition_to! :setting_up
        assessment.transition_to! :self_assessment_launched
      end
    end

    trait :employee_assessment_launched do
      after(:create) do |assessment, _|
        assessment.transition_to! :setting_up
        assessment.transition_to! :self_assessment_launched
        assessment.transition_to! :self_assessment_closed
        assessment.transition_to! :employee_assessment_launched
      end
    end

    trait :employee_assessment_processed do
      after(:create) do |assessment, _|
        assessment.transition_to! :setting_up
        assessment.transition_to! :self_assessment_launched
        assessment.transition_to! :self_assessment_closed
        assessment.transition_to! :employee_assessment_launched
        assessment.transition_to! :employee_assessment_closed
        assessment.transition_to! :employee_assessment_processed
      end
    end

    trait :with_country do
      country { create(:country) }
    end
  end
end
