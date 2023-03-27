FactoryBot.define do
  factory :answer do
    # Staff
    trait :likert do
      association :question, :likert
      association :submission, :employee
      association :answer_value, factory: :likert_value
    end

    trait :likert_na do
      association :question, :likert_na
      association :submission, :employee
      association :answer_value, factory: :likert_na_value
    end

    trait :reverse_likert do
      association :question, :likert, :reverse
      association :submission, :employee
      association :answer_value, factory: :likert_value
    end

    trait :tick do
      association :question, :tick
      association :submission, :employee

      before(:create) do |answer, evaluator|
        question = evaluator.question
        # Answer no to everything.
        answer.answer_value = TickValue.from_submitted_options(question, nil)
      end
    end

    # Student
    trait :student_likert do
      association :question, :student_likert
      association :submission, :student
      association :answer_value, factory: :likert_value
    end

    trait :student_likert_na do
      association :question, :student_likert_na
      association :submission, :student
      association :answer_value, factory: :likert_na_value
    end

    trait :student_reverse_likert do
      association :question, :student_likert, :reverse
      association :submission, :student
      association :answer_value, factory: :likert_value
    end

    trait :student_tick do
      association :question, :student_tick
      association :submission, :student

      before(:create) do |answer, evaluator|
        question = evaluator.question
        # Answer no to everything.
        answer.answer_value = TickValue.from_submitted_options(question, nil)
      end
    end

    # Champion
    trait :progress do
      association :question, :progress
      association :submission, :representative
      association :answer_value, factory: :progress_value
    end

    trait :rep_tick do
      association :question, :rep_tick
      association :submission, :representative

      before(:create) do |answer, evaluator|
        question = evaluator.question
        # Answer no to everything.
        answer.answer_value = TickValue.from_submitted_options(question, nil)
      end
    end
  end
end
