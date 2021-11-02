# Some pages are too long for the test and we need to scroll down to see the whole page.
def scroll_page
  page.execute_script 'window.scrollBy(0,5000)'
end
