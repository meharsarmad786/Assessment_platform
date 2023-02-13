class StaffSurvey < Result
  include Demographics

  demographic_enum sex: {
    man: 0, woman: 1, prefer_not_to_say: 2, intersex: 3, trans_man: 4,
    trans_woman: 5, not_listed: 6, none: 7
  }, _prefix: true
  demographic_enum gender: {
    man: 0, woman: 1, trans_man: 2, trans_woman: 3, non_binary: 4,
    prefer_not_to_say: 5, matches_assignment_at_birth: 6, none: 8
  }, _prefix: true
  demographic_enum sexuality: {
    lgbq: 0, heterosexual: 1, prefer_not_to_say: 2, none: 4
  }, _prefix: true
  demographic_enum religion: {
    none: 0, muslim: 1, hindu: 2, buddhist: 3, christian: 4, jewish: 5,
    prefer_not_to_say: 6, other: 7, sikh: 8
  }, _prefix: true
  demographic_enum parental_status: {
    parent: 0, carer: 1, guardian: 2, none: 3,
    prefer_not_to_say: 4, parent_or_guardian: 5
  }, _prefix: true
  demographic_enum disability: { yes: 0, no: 1, prefer_not_to_say: 2, additional_needs: 3, both: 4 }, _prefix: true
  demographic_enum belief_in_equal_opportunities: {
    yes: 0, no: 1, prefer_not_to_say: 2
  }, _prefix: true
  demographic_enum ethnic_group: {
    white_british: 0,
    white_irish: 1,
    white_traveller: 2,
    white_other: 3,
    white_any: 22,
    mixed_white_and_black_caribbean: 4,
    mixed_white_and_black_african: 5,
    mixed_white_and_asian: 6,
    mixed_other: 7,
    asian_indian: 8,
    asian_pakistani: 9,
    asian_bangladeshi: 10,
    asian_chinese: 11,
    asian_other: 12,
    black_african: 13,
    black_caribbean: 14,
    black_other: 15,
    other_arab: 16,
    other_other: 17,
    prefer_not_to_say: 18,
    asian_or_asian_british: 19,
    black_african_caribbean_or_black_british: 20,
    indigenous: 21
  }, _prefix: true

  # New for V2
  demographic_enum disability_declared: { yes: 0, no: 1, prefer_not_to_say: 2 },
    _prefix: true
  demographic_enum identifies_disability_as: {
    physical: 0, invisible: 1, chronic: 2, neurodivergence: 3, learning: 4,
    mental_health: 5, other: 6, prefer_not_to_say: 7
  }, _prefix: true
  demographic_enum age: {
    "16_19": 0, "20_39": 1, "30_39": 2, "40_49": 3, "50_59": 4,
    "60_plus": 5, prefer_not_to_say: 6
  }, _prefix: true
  demographic_enum single_parent: { yes: 0, no: 1, prefer_not_to_say: 2 },
    _prefix: true
  demographic_enum pregnancy: { yes: 0, no: 1, prefer_not_to_say: 2 },
    _prefix: true
  demographic_enum socio_economic_status: {
    never_lower: 0, currently_lower: 1, previously_lower: 2,
    prefer_not_to_say: 3
  }, _prefix: true

  demographics_unfilterable! :disability_declared, :identifies_disability_as

  belongs_to :employee

  # Returns which country this submission is for. It'll either be the lsubmission's location or the whole assessment location.
  def country
    if submission.location.present?
      submission.location.country
    else
      submission.assessment.country
    end
  end

  def survey_type
    :employee
  end

  class << self
    def demographics_by_version(version)
      filtered_enums = {}
      send(version).each do |key, values|
        filtered_enums[key] = StaffSurvey.send(key.pluralize).slice(*values)
      end
      filtered_enums.with_indifferent_access
    end

    def filterable_demographics_by_version(version)
      case version
      when 'v1'
        ['sex', 'gender', 'sexuality', 'ethnic_group', 'disability', 'religion', 'parental_status']
      when 'v2'
        ['sex', 'gender', 'sexuality', 'ethnic_group', 'disability', 'religion', 'age', 'parental_status', 'socio_economic_status', 'single_parent', 'pregnancy']
      else
        []
      end
    end

    def v1
      @v1 ||= {
        sex: [:man, :woman, :prefer_not_to_say],
        gender: [
          :man, :woman, :trans_man, :trans_woman,
          :non_binary, :prefer_not_to_say
        ],
        sexuality: [:lgbq, :heterosexual, :prefer_not_to_say],
        religion: [
          :none, :muslim, :hindu, :buddhist, :christian, :jewish,
          :other, :prefer_not_to_say
        ],
        parental_status: [
          :parent, :carer, :guardian, :none, :prefer_not_to_say
        ],
        disability: [:yes, :no, :prefer_not_to_say],
        belief_in_equal_opportunities: [:yes, :no, :prefer_not_to_say],
        ethnic_group: [
          :white_british, :white_irish, :white_traveller,
          :white_other, :mixed_white_and_black_caribbean,
          :mixed_white_and_black_african, :mixed_white_and_asian, :mixed_other,
          :asian_indian, :asian_pakistani, :asian_bangladeshi, :asian_chinese,
          :asian_other, :black_african, :black_caribbean, :black_other,
          :other_arab, :other_other, :prefer_not_to_say
        ]
      }.with_indifferent_access
    end

    def v2
      @v2 ||= {
        sex: [
          :man, :woman, :intersex, :trans_woman, :trans_man,
          :not_listed, :none, :prefer_not_to_say
        ],
        gender: [
          :matches_assignment_at_birth, :non_binary,
          :none, :prefer_not_to_say
        ],
        sexuality: [
          :heterosexual, :lgbq, :none, :prefer_not_to_say
        ],
        ethnic_group: [
          :other_arab, :asian_or_asian_british,
          :black_african_caribbean_or_black_british, :indigenous,
          :mixed_other, :white_any, :other_other,
          :prefer_not_to_say
        ],
        disability: [:yes, :additional_needs, :both, :no, :prefer_not_to_say],
        disability_declared: [:yes, :no, :prefer_not_to_say],
        identifies_disability_as: [
          :physical, :invisible, :chronic, :neurodivergence, :learning,
          :mental_health, :other, :prefer_not_to_say
        ],
        religion: [
          :none, :christian, :buddhist, :hindu, :jewish, :muslim, :sikh,
          :other, :prefer_not_to_say
        ],
        age: [
          :"16_19", :"20_39", :"30_39", :"40_49", :"50_59", :"60_plus",
          :prefer_not_to_say
        ],
        parental_status: [
          :none, :parent_or_guardian, :carer, :prefer_not_to_say
        ],
        single_parent: [:yes, :no, :prefer_not_to_say],
        pregnancy: [:yes, :no, :prefer_not_to_say],
        socio_economic_status: [
          :never_lower, :currently_lower, :previously_lower, :prefer_not_to_say
        ]
      }.with_indifferent_access
    end

    def optional_v2_demographics
      %w(disability_declared identifies_disability_as pregnancy single_parent)
    end

    # Snippet of SQL that refers to the demographics we don't want to group
    # up e.g. 'prefer not to say'.
    def excluded_demographics_sql(table)
      <<~SQL.squish.freeze
        ((#{table}.gender IS NULL OR #{table}.gender != 5)
        AND (#{table}.sex IS NULL OR #{table}.sex != 2)
        AND (#{table}.sexuality IS NULL OR #{table}.sexuality != 2)
        AND (#{table}.religion IS NULL OR #{table}.religion != 6)
        AND (#{table}.parental_status IS NULL OR #{table}.parental_status != 4)
        AND (#{table}.disability IS NULL OR #{table}.disability != 2)
        AND (#{table}.ethnic_group IS NULL OR #{table}.ethnic_group != 18))
      SQL
    end
  end
end
