# This class is used to construct the colour bars for questions or sections.
class ColourBar
  # Initializes the ColourBar with a collection of AggregatedAnswers
  def self.with_answers(aggregated_answers)
    self.new(aggregated_answers)
  end

  # This method is needed if the colour bar is for a section.
  # Takes a section and sets @section.
  def for_section(section)
    @section = section
    return self
  end

  # This method is needed if the colour bar is for a question.
  # Takes a question and sets @question.
  def for_question(question)
    @question = question
    return self
  end

  # Returns the percentage width of the red section of the colour bar.
  def red
    # if there are no aggregated answers return 0	
    return 0 if @aggregated_answers.none?

    fetch_agg_answers_and_questions unless @agg_answers_and_questions.present?

    red_width = [:negative, :very_negative].sum do |option|
      count_responses_for(@agg_answers_and_questions, option)
    end

    return (100 * red_width.to_f / total_num_responses).to_i
  end

  # Returns the percentage width of the amber section of the colour bar.
  # (Because red bar is layered **on top of** the amber, this width is actually
  # red + amber).
  def amber
    # if there are no aggregated answers return 0	
    return 0 if @aggregated_answers.none?
    
    fetch_agg_answers_and_questions unless @agg_answers_and_questions.present?
    
    amber_width = [:neutral, :negative, :very_negative].sum do |option|
      count_responses_for(@agg_answers_and_questions, option)
    end
    
    return (100 * amber_width.to_f / total_num_responses).to_i
  end

  # Returns the percentage width of the green section of the colour bar.
  # (Always 100%)
  def green; 100 end

  private
  # I've tucked this down here to encourage the use of `.with_answers()`
  def initialize(aggregated_answers)
    @aggregated_answers = aggregated_answers
  end

  # Returns a hash of the possible options with the corresponding enum value for
  # questions where `reverse_score` is false or true.
  def options
    {
      very_positive: { normal: 4, reverse: 0 },
      positive:      { normal: 3, reverse: 1 },
      neutral:       { normal: 2, reverse: 2 },
      negative:      { normal: 1, reverse: 3 },
      very_negative: { normal: 0, reverse: 4 }
    }
  end

  # Returns the number of responses for a given response option,
  # e.g. `:positive`. Takes a response option and a joined table of aggregated
  # answers and questions.
  def count_responses_for(agg_answers_and_questions, option)
    agg_answers_and_questions.where(
        'answer_value_chosen_option = ? AND questions.reverse_score = ?',
        options[option][:normal],
        false
      )
      .or(agg_answers_and_questions.where(
        'answer_value_chosen_option = ? AND questions.reverse_score = ?',
        options[option][:reverse],
        true
      ))
      .sum(:num_of_responses)
  end

  # Sets @agg_answers_and_questions to a specific question or a section
  # of questions.
  def fetch_agg_answers_and_questions
    if @section.present?
      @agg_answers_and_questions = @aggregated_answers
        .joins(:question)
        .where(questions: {section_id: @section.id})
    elsif @question.present?
      @agg_answers_and_questions = @aggregated_answers
        .joins(:question)
        .where(question_id: @question.id)
    else
      message = "To use ColourBar you must call `for_section` or `for_question`"
      + " on a ColourBar instance."
      raise message
    end
  end

  # Returns the total number of responses for the @agg_answers_and_questions.
  def total_num_responses
    [:very_positive, :positive, :neutral,
      :negative, :very_negative].sum do |option|
        count_responses_for(@agg_answers_and_questions, option)
      end
  end
end