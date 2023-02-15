require 'rails_helper'

RSpec.describe DemographicsData::Row, type: :model do
  context 'for staff' do
    context 'When there is a single demographic' do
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

      subject { DemographicsData::Row.new(data, :staff) }

      it 'can return colour_bar_percentages' do
        expected_result = OpenStruct.new({ green: 50.0, red: 50.0, amber: 0.0, grey: 0.0 })
        expect(subject.colour_bar_percentages).to eq(expected_result)
      end

      it 'can return an id' do
        expected_result = 'sex-woman'
        expect(subject.id).to eq(expected_result)
      end

      it 'can return a display label' do
        expected_result = 'Women'
        expect(subject.i18n_label).to eq(expected_result)
      end

      it 'can return a raw label' do
        expected_result = 'woman'
        expect(subject.label).to eq(expected_result)
      end

      it 'can return label_keys' do
        expected_result = ['sex']
        expect(subject.label_keys).to eq(expected_result)
      end

      it 'can return as_demographic' do
        expected_result = { 'sex' => 1 }
        expect(subject.as_demographic).to eq(expected_result)
      end
    end

    context 'When there are combined demographics' do
      let(:data) do
        {
          'negative' => 1,
          'positive' => 1,
          'total' => 2,
          'sex' => 1,
          'ethnic_group' => 14,
          'percent_negative' => 0.5e0,
          'percent_positive' => 0.5e0
        }
      end

      subject { DemographicsData::Row.new(data, :staff) }

      it 'can return colour_bar_percentages' do
        expected_result = OpenStruct.new({ green: 50.0, red: 50.0, amber: 0.0, grey: 0.0 })
        expect(subject.colour_bar_percentages).to eq(expected_result)
      end

      it 'can return an id' do
        expected_result = 'sex-ethnic_group-woman-black_caribbean'
        expect(subject.id).to eq(expected_result)
      end

      it 'can return a display label' do
        expected_result = 'Women, Black Carribean'
        expect(subject.i18n_label).to eq(expected_result)
      end

      it 'can return a raw label' do
        expected_result = 'woman, black_caribbean'
        expect(subject.label).to eq(expected_result)
      end

      it 'can return label_keys' do
        expected_result = ['sex', 'ethnic_group']
        expect(subject.label_keys).to eq(expected_result)
      end

      it 'can return as_demographic' do
        expected_result = { 'ethnic_group' => 14, 'sex' => 1 }
        expect(subject.as_demographic).to eq(expected_result)
      end
    end
  end

  context 'for students' do
    context 'When there is a single demographic' do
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

      subject { DemographicsData::Row.new(data, :student) }

      it 'can return colour_bar_percentages' do
        expected_result = OpenStruct.new({ green: 50.0, red: 50.0, amber: 0.0, grey: 0.0 })
        expect(subject.colour_bar_percentages).to eq(expected_result)
      end

      it 'can return an id' do
        expected_result = 'sex-girl'
        expect(subject.id).to eq(expected_result)
      end

      it 'can return a display label' do
        expected_result = 'Girl'
        expect(subject.i18n_label).to eq(expected_result)
      end

      it 'can return a raw label' do
        expected_result = 'girl'
        expect(subject.label).to eq(expected_result)
      end

      it 'can return label_keys' do
        expected_result = ['sex']
        expect(subject.label_keys).to eq(expected_result)
      end

      it 'can return as_demographic' do
        expected_result = { 'sex' => 1 }
        expect(subject.as_demographic).to eq(expected_result)
      end
    end

    context 'When there are combined demographics' do
      let(:data) do
        {
          'negative' => 1,
          'positive' => 1,
          'total' => 2,
          'sex' => 1,
          'ethnic_group' => 2,
          'percent_negative' => 0.5e0,
          'percent_positive' => 0.5e0
        }
      end

      subject { DemographicsData::Row.new(data, :student) }

      it 'can return colour_bar_percentages' do
        expected_result = OpenStruct.new({ green: 50.0, red: 50.0, amber: 0.0, grey: 0.0 })
        expect(subject.colour_bar_percentages).to eq(expected_result)
      end

      it 'can return an id' do
        expected_result = 'sex-ethnic_group-girl-black_african_caribbean_or_black_british'
        expect(subject.id).to eq(expected_result)
      end

      it 'can return a display label' do
        expected_result = 'Girl, Black'
        expect(subject.i18n_label).to eq(expected_result)
      end

      it 'can return a raw label' do
        expected_result = 'girl, black_african_caribbean_or_black_british'
        expect(subject.label).to eq(expected_result)
      end

      it 'can return label_keys' do
        expected_result = ['sex', 'ethnic_group']
        expect(subject.label_keys).to eq(expected_result)
      end

      it 'can return as_demographic' do
        expected_result = { 'ethnic_group' => 2, 'sex' => 1 }
        expect(subject.as_demographic).to eq(expected_result)
      end
    end
  end
end
