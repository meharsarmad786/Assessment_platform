class StaffSurvey < Result
  include Demographics

  demographic_enum sex: {
    man: 0,
    woman: 1,
    intersex: 3,
    trans_woman: 5,
    trans_man: 4,
    not_listed: 6,
    none: 7,
    prefer_not_to_say: 2
  }, _prefix: true
  demographic_enum gender: {
    matches_assignment_at_birth: 6,
    non_binary: 4,
    none: 8,
    _man: 0, # deprecated
    _woman: 1, # deprecated
    _trans_man: 2, # deprecated
    _trans_woman: 3, # deprecated
    prefer_not_to_say: 5
  }, _prefix: true
  demographic_enum sexuality: {
    heterosexual: 1,
    lgbq: 0,
    none: 4,
    prefer_not_to_say: 2
  }, _prefix: true
  demographic_enum ethnic_group: {
    other_arab: 16,
    asian_or_asian_british: 19,
    black_african_caribbean_or_black_british: 20,
    indigenous: 21,
    mixed_other: 7,
    white_any: 22,
    other_other: 17,
    _prefer_not_to_say: 18,
    _white_british: 0, # deprecated
    _white_irish: 1, # deprecated
    _white_traveller: 2, # deprecated
    _white_other: 3, # deprecated
    _mixed_white_and_black_caribbean: 4, # deprecated
    _mixed_white_and_black_african: 5, # deprecated
    _mixed_white_and_asian: 6, # deprecated
    _asian_indian: 8, # deprecated
    _asian_pakistani: 9, # deprecated
    _asian_bangladeshi: 10, # deprecated
    _asian_chinese: 11, # deprecated
    _asian_other: 12, # deprecated
    _black_african: 13, # deprecated
    _black_caribbean: 14, # deprecated
    _black_other: 15 # deprecated
  }, _prefix: true
  demographic_enum disability: {
    yes: 0,
    additional_needs: 3,
    both: 4,
    no: 1,
    prefer_not_to_say: 2
  }, _prefix: true
  demographic_enum disability_declared: {
    yes: 0,
    no: 1,
    prefer_not_to_say: 2
  }, _prefix: true
  demographic_enum identifies_disability_as: {
    physical: 0,
    invisible: 1,
    chronic: 2,
    learning: 4,
    mental_health: 5,
    other: 6,
    prefer_not_to_say: 7
  }, _prefix: true
  demographic_enum religion: {
    none: 0,
    christian: 4,
    buddhist: 3,
    hindu: 2,
    jewish: 5,
    muslim: 1,
    sikh: 8,
    other: 7,
    prefer_not_to_say: 6
  }, _prefix: true
  demographic_enum age: {
    "16_19": 0,
    "20_39": 1,
    "30_39": 2,
    "40_49": 3,
    "50_59": 4,
    "60_plus": 5,
    prefer_not_to_say: 6
  }, _prefix: true
  demographic_enum parental_status: {
    none: 3,
    parent_or_guardian: 5,
    carer: 1,
    _parent: 0, # deprecated
    _guardian: 2, # deprecated
    prefer_not_to_say: 4
  }, _prefix: true
  demographic_enum single_parent: {
    yes: 0,
    no: 1,
    prefer_not_to_say: 2
  }, _prefix: true
  demographic_enum pregnancy: {
    yes: 0,
    no: 1,
    not_applicable: 2,
    prefer_not_to_say: 3
  }, _prefix: true
  demographic_enum socio_economic_status: {
    never_lower: 0,
    currently_lower: 1,
    previously_lower: 2,
    prefer_not_to_say: 3
  }, _prefix: true
  demographic_enum belief_in_equal_opportunities: {
    _yes: 0, # deprecated
    _no: 1, # deprecated
    _prefer_not_to_say: 2 # deprecated
  }, _prefix: true

  # New demographic enums for enhanced framework
  demographic_enum mental_health_experience: {
    yes: 0,
    no: 1,
    prefer_not_to_say: 2
  }, _prefix: true

  demographic_enum neurodiversity_experience: {
    yes: 0,
    no: 1,
    prefer_not_to_say: 2
  }, _prefix: true

  demographic_enum lived_care_experience: {
    yes: 0,
    no: 1,
    prefer_not_to_say: 2
  }, _prefix: true

  demographic_enum menopause_status: {
    not_applicable: 0,
    pre_menopause: 1,
    peri_menopause: 2,
    post_menopause: 3,
    prefer_not_to_say: 4
  }, _prefix: true

  demographic_enum menopause_support_needed: {
    yes: 0,
    no: 1,
    prefer_not_to_say: 2
  }, _prefix: true

  demographic_enum pregnancy_status: {
    yes: 0,
    no: 1,
    not_applicable: 2,
    prefer_not_to_say: 3
  }, _prefix: true

  demographic_enum migration_background: {
    yes: 0,
    no: 1,
    prefer_not_to_say: 2
  }, _prefix: true

  demographic_enum migration_type: {
    first_generation: 0,
    second_generation: 1,
    refugee: 2,
    asylum_seeker: 3,
    other: 4,
    prefer_not_to_say: 5
  }, _prefix: true

  demographics_unfilterable! :disability_declared,
    :belief_in_equal_opportunities,
    :socio_economic_status,
    :mental_health_conditions,
    :neurodiversity_conditions,
    :disability_conditions,
    :lived_care_types,
    :caring_responsibilities,
    :languages_spoken,
    :nationality

  demographics_optional! :disability_declared,
    :identifies_disability_as,
    :pregnancy,
    :single_parent,
    :belief_in_equal_opportunities,
    :mental_health_experience,
    :mental_health_conditions,
    :neurodiversity_experience,
    :neurodiversity_conditions,
    :disability_conditions,
    :lived_care_experience,
    :lived_care_types,
    :menopause_status,
    :menopause_support_needed,
    :pregnancy_status,
    :caring_responsibilities,
    :nationality,
    :languages_spoken,
    :migration_background,
    :migration_type

  belongs_to :employee

  EXCLUDED_DEMOGRAPHICS = [
    [:gender, :prefer_not_to_say],
    [:sex, :prefer_not_to_say],
    [:sexuality, :prefer_not_to_say],
    [:religion, :prefer_not_to_say],
    [:parental_status, :prefer_not_to_say],
    [:disability, :prefer_not_to_say],
    [:ethnic_group, :prefer_not_to_say],
    [:mental_health_experience, :prefer_not_to_say],
    [:neurodiversity_experience, :prefer_not_to_say],
    [:lived_care_experience, :prefer_not_to_say],
    [:menopause_status, :prefer_not_to_say],
    [:menopause_support_needed, :prefer_not_to_say],
    [:pregnancy_status, :prefer_not_to_say],
    [:migration_background, :prefer_not_to_say],
    [:migration_type, :prefer_not_to_say]
  ].freeze

  # Snippet of SQL that refers to the demographics we don't want to group
  # up e.g. 'prefer not to say'.
  def self.excluded_demographics_sql(table)
    conditions = EXCLUDED_DEMOGRAPHICS.map do |enum, value|
      "(#{table}.#{enum} IS NULL OR #{table}.#{enum} != #{send(enum.to_s.pluralize)[value]})"
    end
    "(#{conditions.join(" AND ")})"
  end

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

  # Helper methods for enhanced demographic data handling

  # Returns effective disability conditions, prioritizing the new JSON field over the old enum
  def effective_disability_conditions
    disability_conditions.presence || [identifies_disability_as].compact
  end

  # Returns effective sex information, including custom text if provided
  def effective_sex_info
    if sex_not_listed_text.present?
      "#{sex} (#{sex_not_listed_text})"
    else
      sex.to_s
    end
  end
end
