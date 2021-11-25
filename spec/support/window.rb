module WindowHelpers
  # Temporarily resize the Capybara window, and then put it back how it was.
  # Don't resize yourself, it doesn't reset automatically.
  #
  # NOTE: For reasons known only to the Capybara development team, you cannot
  # use this in an `around` block, as much as you'd like to.
  def resize_to(width, height)
    cw, ch = page.current_window.size
    page.current_window.resize_to width, height
    yield
    page.current_window.resize_to cw, ch
  end
end
