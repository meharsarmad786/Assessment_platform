class StudentSurvey < Result
  belongs_to :student

  enum sex: {
    boy: 0, girl: 1, intersex: 2, prefer_not_to_say: 3, not_listed: 4, none: 5
  }, _prefix: true
  enum ethnic_group: {
    other_arab: 0, asian_or_asian_british: 1, black_african_caribbean_or_black_british: 2,
    indigenous: 3, mixed_other: 4, white_any: 5, other_other: 6, prefer_not_to_say: 7
  }, _prefix: true
  enum disability: {
    yes: 0, no: 1, prefer_not_to_say: 2, additional_needs: 3, both: 4
  }, _prefix: true
  enum identifies_disability_as: {
    physical: 0, invisible: 1, chronic: 2, neurodivergence: 3, learning: 4,
    mental_health: 5, other: 6, prefer_not_to_say: 7
  }, _prefix: true
  enum religion: {
    none: 0, muslim: 1, hindu: 2, buddhist: 3, christian: 4, jewish: 5,
    prefer_not_to_say: 6, other: 7, sikh: 8
  }, _prefix: true
  enum age_group: {
    group_a: 0, group_b: 1, group_c: 2, group_d: 3, group_e: 4,
    group_f: 5, prefer_not_to_say: 6, group_g: 7
  }, _prefix: true
  enum parental_status: {
    carer: 0, none: 1, prefer_not_to_say: 2, parent_or_guardian: 3
  }, _prefix: true
  enum single_parent: {
    yes: 0, no: 1, prefer_not_to_say: 2
  }, _prefix: true
  enum socio_economic_status: {
    never_lower: 0, currently_lower: 1, previously_lower: 2, prefer_not_to_say: 3
  }, _prefix: true

  # Useful for constructing big SQL queries with all the demographics
  ALL_DEMOGRAPHICS = [
    :sex,
    :ethnic_group,
    :disability,
    :identifies_disability_as,
    :religion,
    :age_group,
    :parental_status,
    :single_parent,
    :socio_economic_status
  ]

  # Useful for knowing what demographics can be filtered, e.g. for flagging
  # questions as important.
  FILTERABLE_DEMOGRAPHICS = ALL_DEMOGRAPHICS - [:identifies_disability_as]

  # Gotcha: survey_type needs to match the values of our respondent_type enum
  #         See is_completed? in Submission.rb.
  def survey_type
    :student
  end
end
