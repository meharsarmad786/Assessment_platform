class EmployeeAssessment < Result
  enum sex: { male: 0, female: 1, prefer_not_to_say: 2 }, _prefix: true
  enum gender: { man: 0, woman: 1, trans_man: 2, trans_woman: 3, non_binary: 4, prefer_not_to_say: 5 }, _prefix: true
  enum sexuality: { lgbtq: 0, heterosexual: 1, prefer_not_to_say: 2 }, _prefix: true
  enum religion: { none: 0, muslim: 1, hindu: 2, buddhist: 3, christian: 4, jewish: 5, prefer_not_to_say: 6 }, _prefix: true
  enum parental_status: { parent: 0, carer: 1, guardian: 2, none: 3, prefer_not_to_say: 4 }, _prefix: true
  enum disability: { yes: 0, no: 1, prefer_not_to_say: 2 }, _prefix: true
  enum belief_in_equal_opportunities: { yes: 0, no: 1, prefer_not_to_say: 2 }, _prefix: true

  belongs_to :employee

  def survey_type; :employee; end
end
