class RespondentType
  @respondent_type_enum = { employee: 0, representative: 1, student: 2 }

  def self.to_enum
    @respondent_type_enum
  end
end
