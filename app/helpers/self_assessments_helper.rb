module SelfAssessmentsHelper
  
  # Full class names needed for Tailwind JIT to pick them up.
  CLASS_MAP = {
    yes: {
      border: 'border-green-score',
      background: 'bg-green-score',
      text: 'text-green-score',
    },
    in_progress: {
      border: 'border-orange-score',
      background: 'bg-orange-score',
      text: 'text-orange-score',
    },
    no: {
      border: 'border-red-score',
      background: 'bg-red-score',
      text: 'text-red-score',
    },
    dont_know: {
      border: 'border-blue-score',
      background: 'bg-blue-score',
      text: 'text-blue-score'
    }
  }.with_indifferent_access
  
  # Returns all the classes for a score circle on the representatives page,
  # for an entire section (the summed up number circle)
  def score_classes_for(score, answer)
    puts answer
    classes = []
    classes.push CLASS_MAP[answer][:border]
    if score.zero?
      classes.push 'border-2'
    else
      classes.push CLASS_MAP[answer][:background]
    end

    classes.join(' ')
  end

end
