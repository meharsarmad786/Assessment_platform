# This class is used to construct the colour bars for questions or sections.
class AggregatedAnswersColourBar
  # Returns a hash of the possible options with the corresponding enum value for
  # questions where `reverse_score` is false or true.
  OPTIONS_MAP = {
    na:            { normal: 5, reverse: 5 },
    very_positive: { normal: 4, reverse: 0 },
    positive:      { normal: 3, reverse: 1 },
    neutral:       { normal: 2, reverse: 2 },
    negative:      { normal: 1, reverse: 3 },
    very_negative: { normal: 0, reverse: 4 }
  }.freeze

  # Full class names needed for Tailwind JIT to pick them up
  CLASS_MAP = {
    'grey' => {
      bg: 'bg-grey',
      text: 'text-grey'
    },
    'green' => {
      bg: 'bg-green',
      text: 'text-green'
    },
    'amber' => {
      bg: 'bg-orange-dark',
      text: 'text-orange-dark'
    },
    'red' => {
      bg: 'bg-red',
      text: 'text-red'
    }
  }


  # Initializes the ColourBar with a collection of AggregatedAnswers
  def self.with_answers(aggregated_answers)
    new(aggregated_answers)
  end

  # This method is needed if the colour bar is for a section.
  # Takes a section and sets @aggregated_answers and return the ColourBar instance.
  def for_section(section)
    @agg_answers_and_questions = @aggregated_answers
      .joins(:question)
      .where(questions: {section_id: section.id})
    self
  end

  # This method is needed if the colour bar is for a question.
  # Takes a question and sets @aggregated_answers and return the ColourBar instance.
  def for_question(question)
    @agg_answers_and_questions = @aggregated_answers
      .joins(:question)
      .where(question_id: question.id)
    self
  end

  # Returns which colours are present
  def colours
    %w(grey green amber red).reject { |colour| send("#{colour}_score").zero? }
  end

  # Returns the percentage score of the red (negative) answers, rounded to the
  # nearest whole number.
  def red_score
    # if there are no aggregated answers return 0
    return 0 if none?

    red_width = count_responses_for(@agg_answers_and_questions, [
      :negative, :very_negative
    ])

    (100 * red_width.to_f / total_num_responses).round
  end

  # Returns the percentage width of the red section of the colour bar. This is
  # just the same as the red score.
  def red_width
    red_score
  end

  # Returns the percentage score of the amber section of the colour bar (neutral
  # answers), rounded to the nearest whole number.
  def amber_score
    # if there are no aggregated answers return 0
    return 0 if none?

    amber_width = count_responses_for(@agg_answers_and_questions, [
      :neutral
    ])

    (100 * amber_width.to_f / total_num_responses).round
  end

  # Returns the percentage width of the amber section of the colour bar.
  # (Because red bar is layered **on top of** the amber, this width is actually
  # red + amber).
  def amber_width
    red_score + amber_score
  end

  # Returns the percentage score of the green (positive) answers, rounded to the
  # nearest whole number.
  def green_score
    # if there are no aggregated answers return 0
    return 0 if none?

    green_width = count_responses_for(@agg_answers_and_questions, [
      :very_positive, :positive
    ])

    (100 * green_width.to_f / total_num_responses).round
  end

  # Returns the percentage width of the green section of the colour bar.
  # (Always 100%)
  def green_width
    green_score + red_score + amber_score
  end

  # Returns the percentage score of the red (negative) answers, rounded to the
  # nearest whole number.
  def grey_score
    # if there are no aggregated answers return 0
    return 0 if none?

    grey_width = count_responses_for(@agg_answers_and_questions, [
      :na
    ])

    (100 * grey_width.to_f / total_num_responses).round
  end

  # Returns the percentage width of the grey section of the colour bar. This is
  # just the same as the grey score.
  def grey_width
    100
  end

  private

  def none?
    @none ||= !@agg_answers_and_questions
      .where("jsonb_typeof(answer_value_chosen_option) = 'number'")
      .exists?
  end

  # I've tucked this down here to encourage the use of `.with_answers()`
  def initialize(aggregated_answers)
    @aggregated_answers = aggregated_answers
  end

  # Returns the number of responses for an array of response options,
  # e.g. [:very_positive, :positive]. Takes an array of response options and
  # a joined table of aggregated answers and questions.
  def count_responses_for(agg_answers_and_questions, options)
    # Likert questions can have reverse_score `true` or `false`.
    # We need the correct enum values for both.
    #
    # Convert to_s so PostgreSQL can cleanly cast to jsonb.
    normal_values = options.map { |option| OPTIONS_MAP[option][:normal].to_s }
    reverse_values = options.map { |option| OPTIONS_MAP[option][:reverse].to_s }

    # Do not try to pre-limit aggregated_answers to only likert, and then
    # case answer_value_chosen_option to integer. PostgreSQL's query planner
    # will sometimes reaarrange conditionals and will put the IN clause
    # _before_ the type check.
    agg_answers_and_questions.
      where(
        'answer_value_chosen_option IN (?) AND questions.reverse_score = ?'.freeze,
        normal_values,
        false
      )
      .or(agg_answers_and_questions.
          where(
            'answer_value_chosen_option IN (?) AND questions.reverse_score = ?'.freeze,
            reverse_values,
            true
          )
      ).sum(:num_of_responses)
  end

  # Returns the total number of responses for the @agg_answers_and_questions.
  def total_num_responses
    count_responses_for(@agg_answers_and_questions, OPTIONS_MAP.keys)
  end
end
