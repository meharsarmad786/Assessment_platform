FactoryBot.define do
  factory :department do
    # Close enough.
    name { FFaker::Education.school_generic_name }
    organisation
  end
end
