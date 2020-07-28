module ApplicationHelper

  # Returns an array of colour combinations, which are used for the
  # Section nodules
  def colours
    [
      { background: 'white', icon: 'black'},
      { background: 'pink', icon: 'red'},
      { background: 'yellow-dark', icon: 'green'},
      { background: 'blue-light-pastel', icon: 'purple-dark'},
      { background: 'orange-dark', icon: 'pink'},
      { background: 'green', icon: 'blue-light-pastel'},
      { background: 'red', icon: 'pink'},
      { background: 'yellow-dark', icon: 'red'},
      { background: 'pink', icon: 'green'},
      { background: 'blue-light-pastel', icon: 'red'},
      # TODO: change these to different colour combinations. I've just reused
      # the first two so we have the same number of colours as there are sections
      # in the longest assessment.
      { background: 'white', icon: 'black'},
      { background: 'pink', icon: 'red'},
    ]
  end

  def markdown(text)
    Markdown.new(text).to_html.html_safe
  end

  # Helper to format the time since an assessment was launched in days.
  def days_ago_in_words(date)
    diff = Time.now - date.to_time
    pluralize(diff.to_i / 86400, 'day')
  end
end
