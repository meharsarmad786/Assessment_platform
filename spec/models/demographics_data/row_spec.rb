require 'rails_helper'

RSpec.describe DemographicsData::Row, type: :model do
  let(:data) do
    {
      'negative' => 1,
      'positive' => 1,
      'total' => 2,
      'sex' => 1,
      'percent_negative' => 0.5e0,
      'percent_positive' => 0.5e0
    }
  end

  subject { DemographicsData::Row.new(data) }

  it 'can return colour_bar_percentages' do
    expected_result = OpenStruct.new({ green: 50.0, red: 50.0, amber: 0.0, grey: 0.0 })
    expect(subject.colour_bar_percentages).to eq(expected_result)
  end

  it 'can return label' do
    expected_result = 'woman'
    expect(subject.label).to eq(expected_result)
  end

  it 'can return label_key' do
    expected_result = 'sex'
    expect(subject.label_key).to eq(expected_result)
  end
end
