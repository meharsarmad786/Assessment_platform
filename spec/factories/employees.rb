FactoryBot.define do

  factory :employee do
    email { FFaker::Internet.email }
    organisation
  end

end
