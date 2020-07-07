import { Controller } from "stimulus"

export default class extends Controller {
  static targets = ["newLocation", "fieldInputTemplate"]

  // When the add button is clicked on the locations new view,
  // a new field is added to the form
  addLocation(event) {
    event.preventDefault()
    var content = this.fieldInputTemplateTarget.innerHTML.replace(/UNIQUE_ID/g, new Date().valueOf())
    this.newLocationTarget.insertAdjacentHTML('beforebegin', content)
  }


  // When the remove button on a location field is clicked,
  // the field is removed from the form
  removeLocation(event) {
    event.preventDefault()
    let item = event.target.closest(".location-field")
    item.parentNode.removeChild(item)
  }
}
