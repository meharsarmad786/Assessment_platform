class EmployeeAssessment < Result
  enum sex: {
    man: 0, woman: 1, prefer_not_to_say: 2, intersex: 3, trans_man: 4,
    trans_woman: 5, not_listed: 6, none: 7
  }, _prefix: true
  enum gender: {
    man: 0, woman: 1, trans_man: 2, trans_woman: 3, non_binary: 4,
    prefer_not_to_say: 5, matches_assignment_at_birth: 6, variant_identity: 7,
    none: 8
  }, _prefix: true
  enum sexuality: {
    lgbq: 0, heterosexual: 1, prefer_not_to_say: 2,
    not_listed: 3, none: 4
  }, _prefix: true
  enum religion: {
    none: 0, muslim: 1, hindu: 2, buddhist: 3, christian: 4, jewish: 5,
    prefer_not_to_say: 6, other: 7, sikh: 8
  }, _prefix: true
  enum parental_status: {
    parent: 0, carer: 1, guardian: 2, none: 3,
    prefer_not_to_say: 4, parent_or_guardian: 5, something_else: 6
  }, _prefix: true
  enum disability: { yes: 0, no: 1, prefer_not_to_say: 2 }, _prefix: true
  enum belief_in_equal_opportunities: {
    yes: 0, no: 1, prefer_not_to_say: 2
  }, _prefix: true
  enum ethnic_group: {
    white_british: 0,
    white_irish: 1,
    white_traveller: 2,
    white_other: 3,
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

  belongs_to :employee

  def survey_type; :employee; end

  class << self
    def demographics_by_version(version)
      filtered_enums = {}
      send(version).each do |key, values|
        filtered_enums[key] = EmployeeAssessment.send(key).slice(*values)
      end
      filtered_enums.with_indifferent_access
    end


    def v1
      @v1 ||= {
        sexes: [:man, :woman, :prefer_not_to_say],
        genders: [
          :man, :woman, :trans_man, :trans_woman,
          :non_binary, :prefer_not_to_say
        ],
        sexualities: [:lgbq, :heterosexual, :prefer_not_to_say],
        religions: [
          :none, :muslim, :hindu, :buddhist, :christian, :jewish,
          :other, :prefer_not_to_say
        ],
        parental_statuses: [
          :parent, :carer, :guardian, :none, :prefer_not_to_say
        ],
        disabilities: [:yes, :no, :prefer_not_to_say],
        belief_in_equal_opportunities: [:yes, :no, :prefer_not_to_say],
        ethnic_groups: [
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
        sexes: [
          :man, :woman, :intersex, :trans_man, :trans_woman,
          :not_listed, :none, :prefer_not_to_say
        ],
        genders: [
          :matches_assignment_at_birth, :non_binary, :variant_identity,
          :none, :prefer_not_to_say
        ],
        sexualities: [
          :heterosexual, :lgbq, :not_listed, :none, :prefer_not_to_say
        ],
        religions: [
          :none, :christian, :buddhist, :hindu, :jewish, :muslim, :sikh,
          :other, :prefer_not_to_say
        ],
        parental_statuses: [
          :none, :parent_or_guardian, :something_else, :prefer_not_to_say
        ],
        disabilities: [:yes, :no, :prefer_not_to_say],
        ethnic_groups: [
          :other_arab, :asian_or_asian_british,
          :black_african_caribbean_or_black_british, :indigenous,
          :mixed_other, :white_other, :other_other,
          :prefer_not_to_say
        ]
      }.with_indifferent_access
    end
  end
end
