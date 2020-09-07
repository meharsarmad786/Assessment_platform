// This file is automatically compiled by Webpack, along with any other files
// present in this directory. You're encouraged to place your actual application logic in
// a relevant structure within app/javascript and only use these pack files to reference
// that code so it'll be compiled.

require("@rails/ujs").start()
require("turbolinks").start()
require("@rails/activestorage").start()
require("channels")
require("self-assessments.js")


// Uncomment to copy all static images under ../images to the output folder and reference
// them with the image_pack_tag helper in views (e.g <%= image_pack_tag 'rails.png' %>)
// or the `imagePath` JavaScript helper below.
//
// const images = require.context('../images', true)
// const imagePath = (name) => images(name, true)

import 'controllers'
import 'scss/application.scss'
import 'scss/_dashboard.scss'
import 'scss/_results.scss'
import 'scss/_assessments.scss'
import 'scss/_markdown.scss'
import 'scss/_modal.scss'
import 'scss/_tooltip.scss'
import 'scss/_resources.scss'
