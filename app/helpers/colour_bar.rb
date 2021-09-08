# This class is used to construct the colour bars.
class ColourBar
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

  # initialize with an OpenStruct. Values should add up to 100..
  # e.g. OpenStruct.new({ green: 40.0, red: 10.0, amber: 50.0, grey: 0.0 })
  def initialize(colours)
    @colours = colours
  end

  # Returns which colours are present
  def colours
    %w(grey green amber red).reject { |colour| send("#{colour}_score").zero? }
  end

  # Returns the percentage score of the red (negative) answers, rounded to the
  # nearest whole number.
  def red_score
    red_width = @colours.red
    return 0 if red_width.zero?

    (red_width.to_f / total_values).round
  end

  # Returns the percentage width of the red section of the colour bar. This is
  # just the same as the red score.
  def red_width
    red_score
  end

  # Returns the percentage score of the amber section of the colour bar (neutral
  # answers), rounded to the nearest whole number.
  def amber_score
    amber_width = @colours.amber
    return 0 if amber_width.zero?

    (amber_width.to_f / total_values).round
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
    green_width = @colours.green
    return 0 if green_width.zero?

    (green_width.to_f / total_values).round
  end

  # Returns the percentage width of the green section of the colour bar.
  # (Always 100%)
  def green_width
    green_score + red_score + amber_score
  end

  # Returns the percentage score of the red (negative) answers, rounded to the
  # nearest whole number.
  def grey_score
    grey_width = @colours.grey
    return 0 if grey_width.zero?

    (grey_width.to_f / total_values).round
  end

  # Returns the percentage width of the grey section of the colour bar. This is
  # just the same as the grey score.
  def grey_width
    100
  end

  private

  def total_values
    @colours.to_h.values.sum
  end
end
