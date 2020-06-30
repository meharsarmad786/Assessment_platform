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
    ]
  end
end
