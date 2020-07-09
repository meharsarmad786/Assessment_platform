FactoryBot.define do
  factory :employee_assessment do
    employee

    after :create do |employee_assessment|
      create :submission, result: employee_assessment
    end
  end
end
