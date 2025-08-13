class StudentSurvey < Result
  include Demographics

  belongs_to :student
  delegate :organisation, to: :student

  demographic_enum sex: {
    boy: 0, girl: 1, intersex: 2, not_listed: 3, none: 4, prefer_not_to_say: 5
  }, _prefix: true
  demographic_enum ethnic_group: {
    arab: 0, asian_or_asian_british: 1, black_african_caribbean_or_black_british: 2,
    indigenous: 3, gypsy_roma_traveller: 4, jewish: 5, mixed_other: 6, white_any: 7, other_other: 8, prefer_not_to_say: 9
  }, _prefix: true

  demographic_enum identifies_disability_as: {
    yes: 0,
    no: 1,
    prefer_not_to_say: 2
  }, _prefix: true
  demographic_enum religion: {
    none: 0, muslim: 1, hindu: 2, buddhist: 3, christian: 4, jewish: 5,
    prefer_not_to_say: 6, other: 7, sikh: 8
  }, _prefix: true
  demographic_enum age_group: {
    group_a: 0, group_b: 1, group_c: 2, group_d: 3, group_e: 4,
    group_f: 5, prefer_not_to_say: 6, group_g: 7
  }, _prefix: true

  demographic_enum socio_economic_status: {
    never_lower: 0, currently_lower: 1, previously_lower: 2, prefer_not_to_say: 3
  }, _prefix: true

  # New demographic enums for enhanced student framework (age-appropriate)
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

  demographic_enum disability_experience: {
    yes: 0,
    no: 1,
    prefer_not_to_say: 2
  }, _prefix: true

  demographic_enum lived_care_experience: {
    yes: 0,
    no: 1,
    prefer_not_to_say: 2
  }, _prefix: true

  demographic_enum young_carer_status: {
    yes: 0,
    no: 1,
    prefer_not_to_say: 2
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

  demographic_enum pronouns: {
    he_him: 0,
    she_her: 1,
    they_them: 2,
    he_they: 3,
    she_they: 4,
    it_its: 5,
    other: 6,
    prefer_not_to_say: 7
  }, _prefix: true



  demographics_unfilterable! :identifies_disability_as,
    :mental_health_conditions,
    :neurodiversity_conditions,
    :disability_conditions,
    :lived_care_types,
    :caring_responsibilities,
    :languages_spoken,
    :nationality

  demographics_optional! :ethnic_group,
    :mental_health_experience,
    :mental_health_conditions,
    :neurodiversity_experience,
    :neurodiversity_conditions,
    :disability_experience,
    :lived_care_experience,
    :lived_care_types,
    :caring_responsibilities,
    :young_carer_status,
    :nationality,
    :languages_spoken,
    :migration_background,
    :migration_type,
    :pronouns

  # Returns which country this submission is for. It'll either be the submission's location or the whole assessment location.
  def country
    if submission.location.present?
      submission.location.country
    else
      submission.assessment.country
    end
  end

  EXCLUDED_DEMOGRAPHICS = [
    [:sex, :prefer_not_to_say],
    [:ethnic_group, :prefer_not_to_say],
    [:religion, :prefer_not_to_say],
    [:age_group, :prefer_not_to_say],
    [:parental_status, :prefer_not_to_say],
    [:socio_economic_status, :prefer_not_to_say],
    [:mental_health_experience, :prefer_not_to_say],
    [:disability_experience, :prefer_not_to_say],
    [:lived_care_experience, :prefer_not_to_say],
    [:young_carer_status, :prefer_not_to_say],
    [:migration_background, :prefer_not_to_say],
    [:migration_type, :prefer_not_to_say]
  ].freeze

  def survey_type
    :student
  end

  # Convert integer enum value to string for display
  def ethnic_group_text
    return nil unless ethnic_group.present?
    
    ethnic_group_mapping = {
      0 => 'arab',
      1 => 'asian_or_asian_british',
      2 => 'black_african_caribbean_or_black_british',
      3 => 'indigenous',
      4 => 'gypsy_roma_traveller',
      5 => 'jewish',
      6 => 'mixed_other',
      7 => 'white_any',
      8 => 'other_other',
      9 => 'prefer_not_to_say'
    }
    
    ethnic_group_mapping[ethnic_group]
  end

  # Snippet of SQL that refers to the demographics we don't want to group
  # up e.g. 'prefer not to say'.
  def self.excluded_demographics_sql(table)
    conditions = EXCLUDED_DEMOGRAPHICS.map do |enum, value|
      "(#{table}.#{enum} IS NULL OR #{table}.#{enum} != #{send(enum.to_s.pluralize)[value]})"
    end
    "(#{conditions.join(" AND ")})"
  end
end
