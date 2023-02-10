# Used to represent comparing two employee assessments
class ComparisonQuery
  class Comparison
    attr_reader :organisation, :filters, :location, :department, :assessment

    def initialize(organisation, aggregated_answers_scope:, filters: filters = {})
      @organisation = organisation
      @filters = filters

      @location = filters[:location]
      @department = filters[:department]
      @assessment = filters[:assessment]
      @aggregated_answers_scope = aggregated_answers_scope
    end

    def aggregated_answers
      @aggregated_answers ||= AggregatedAnswer.send(@aggregated_answers_scope).where(@filters)
    end

    def data_for_section(section)
      # Is this section part of the assessment?
      if assessment.employee_survey.sections.where(id: section.id).exists?
        # Get all aggregated answers for questions in that section
        aggregated_answers
          .joins(:question)
          .where(questions: { section_id: section.id })
      else
        # Map over old questions; we're being asked for data from
        # a section in a new survey type than ours
        aggregated_answers
          .joins(:question)
          .where(question_id: section.questions.pluck(:old_question_id))
      end
    end

    def data_for_question(question)
      # As above; is this question part of our assessment?
      if assessment.employee_survey.questions.where(id: question.id).exists?
        # Get 'em!
        #
        # You need the join because ColourBar expects it and we're hackin' it
        # right now.
        aggregated_answers.joins(:question).where(question: question)
      else
        # Old question
        aggregated_answers.joins(:question).where(question_id: question.old_question_id)
      end
    end

    # Returns the label for this comparison.
    def label
      return @label if @label

      elements = []
      elements << department.name if department
      elements << location.name if location
      elements << assessment.created_at.year if assessment

      @label = elements.join(', ')
    end

    def responded?
      assessment.staff_surveys.any?
    end

    def as_demographic_data_for(question, demographic_filters = [], aggregated_answers_scope:)
      options = {
        department: department,
        location: location,
        filters: demographic_filters,
        aggregated_answers_scope: aggregated_answers_scope
      }

      survey_result = SurveyResult.new(aggregated_answers_scope)
      survey = survey_result.survey(assessment)

      # Is the question part of our assessment? If not, assume we want old
      # question.
      unless survey.questions.where(id: question.id).exists?
        question = question.old_question
      end

      # It's possible the old question doesn't exist either e.g. if the question
      # isn't mapped. DemographicsData will handle that for us by returning an
      # empty set of data when we inspect it.
      DemographicsData.all(assessment, question, survey_result.all_demographics, options)
    end
  end

  # comparison_options should be an array of { location, department, assessment }
  #
  # This is a bit overly abstracted but will probably be useful
  def self.for(organisation, aggregated_answers_scope:, comparison_options:)
    comparisons = comparison_options.map { |comparison_option| Comparison.new organisation, filters: comparison_option, aggregated_answers_scope: aggregated_answers_scope }
    comparisons.sort_by { |comparison| comparison.assessment.created_at }
  end
end
