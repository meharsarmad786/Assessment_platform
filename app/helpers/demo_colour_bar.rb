# Hard coded for now.
# This class is used to construct the colour bars for demographics.
class DemoColourBar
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

  # Initializes the ColourBar with Demographics
  # Not sure what this data will look like yet, this is currently just hard-coded values for the widths.
  def self.with_demographics(demographics)
    new(demographics)
  end

  # This method is needed if the colour bar is for a section.
  # Takes a section and sets @demographics and return the ColourBar instance.
  def for_section(_section)
    self
  end

  # This method is needed if the colour bar is for a question.
  # Takes a question and sets @demographics and return the ColourBar instance.
  def for_question(_question)
    self
  end

  # Returns which colours are present
  def colours
    %w(grey green amber red).reject { |colour| send("#{colour}_score").zero? }
  end

  # Returns the percentage score of the red (negative) answers, rounded to the
  # nearest whole number.
  def red_score
    # if there are no demographics return 0
    # return 0 if

    red_width = @demographics.red # TO CALCULATE

    return (100 * red_width.to_f / total_num_responses).round
  end

  # Returns the percentage width of the red section of the colour bar. This is
  # just the same as the red score.
  def red_width
    red_score
  end

  # Returns the percentage score of the amber section of the colour bar (neutral
  # answers), rounded to the nearest whole number.
  def amber_score
    # if there are no demographics return 0
    # return 0 if

    amber_width = @demographics.amber # TO CALCULATE

    return (100 * amber_width.to_f / total_num_responses).round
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
    # if there are no demographics return 0
    # return 0 if

    green_width = @demographics.green # TO CALCULATE

    return (100 * green_width.to_f / total_num_responses).round
  end

  # Returns the percentage width of the green section of the colour bar.
  # (Always 100%)
  def green_width
    green_score + red_score + amber_score
  end

  # Returns the percentage score of the red (negative) answers, rounded to the
  # nearest whole number.
  def grey_score
    # if there are no demographics return 0
    # return 0 if

    grey_width = @demographics.grey # TO CALCULATE

    return (100 * grey_width.to_f / total_num_responses).round
  end

  # Returns the percentage width of the grey section of the colour bar. This is
  # just the same as the grey score.
  def grey_width
    0
  end

  private

  def initialize(demographics)
    @demographics = demographics
  end

  def total_num_responses
    # TO CALCULATE
    # this is just for demo values
    @demographics.to_h.values.sum
  end
end
