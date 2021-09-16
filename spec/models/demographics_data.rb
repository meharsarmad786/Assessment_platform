require 'rails_helper'

RSpec.describe DemographicsData, type: :model do
  let(:data) { { "negative"=>1, "positive"=>1, "total"=>2, "sex"=>1, "percent_negative"=>0.5e0, "percent_positive"=>0.5e0 } }

  it 'can return colour_bar_percentages' do
    expected_result = OpenStruct.new({ green: 50.0, red: 50.0, amber: 0.0, grey: 0.0 })
    expect(DemographicsData.colour_bar_percentages(data)).to eq(expected_result)
  end

  it 'can return label' do
    expected_result = "woman"
    expect(DemographicsData.label(data)).to eq(expected_result)
  end

  it 'can return label_key' do
    expected_result = "sex"
    expect(DemographicsData.label_key(data)).to eq(expected_result)
  end
end
