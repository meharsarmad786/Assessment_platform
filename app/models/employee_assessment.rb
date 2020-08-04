class EmployeeAssessment < Result
  enum sex: { male: 0, female: 1, prefer_not_to_say: 2 }, _prefix: true
  enum gender: { man: 0, woman: 1, trans_man: 2, trans_woman: 3, non_binary: 4, prefer_not_to_say: 5 }, _prefix: true
  enum sexuality: { lgbtq: 0, heterosexual: 1, prefer_not_to_say: 2 }, _prefix: true
  enum religion: { none: 0, muslim: 1, hindu: 2, buddhist: 3, christian: 4, jewish: 5, prefer_not_to_say: 6 }, _prefix: true
  enum parental_status: { parent: 0, carer: 1, guardian: 2, none: 3, prefer_not_to_say: 4 }, _prefix: true
  enum disability: { yes: 0, no: 1, prefer_not_to_say: 2 }, _prefix: true
  enum belief_in_equal_opportunities: { yes: 0, no: 1, prefer_not_to_say: 2 }, _prefix: true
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
    prefer_not_to_say: 18
  }, _prefix: true

  belongs_to :employee

  validates_presence_of :sex, :gender, :sexuality, :religion, :parental_status,
    :disability, :belief_in_equal_opportunities, :ethnic_group,
    if: -> { submission&.submitted_at }

  def survey_type; :employee; end

end
