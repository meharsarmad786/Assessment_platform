FactoryBot.define do
  factory :student_survey do
    student

    sex { 0 }
    ethnic_group { 0 }
    disability { 0 }
    identifies_disability_as { 0 }
    religion { 0 }
    age_group { 0 }
    parental_status { 0 }
    single_parent { 0 }
    socio_economic_status { 0 }
  end
end
