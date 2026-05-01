import { Controller } from "@hotwired/stimulus"

// Manages dynamic addition and removal of nested form rows.
// Usage:
//   data-controller="nested-form"
//   data-nested-form-target="items"    — container where rows are appended
//   data-nested-form-target="template" — <template> element with the row markup
//   data-action="nested-form#add"      — on the "Add" button
//   data-action="nested-form#remove"   — on each row's "Remove" button
export default class extends Controller {
  static targets = ["items", "template"]

  add(event) {
    event.preventDefault()

    const timestamp = new Date().getTime()
    const content = this.templateTarget.innerHTML.replace(/TEMPLATE_RECORD/g, timestamp)

    this.itemsTarget.insertAdjacentHTML("beforeend", content)
  }

  remove(event) {
    event.preventDefault()

    const row = event.target.closest("[data-nested-form-row]") || event.currentTarget.closest(".flex")
    if (!row) return

    // If the row has a destroy field (persisted record), mark it for deletion
    const destroyField = row.querySelector(".destroy-field")
    if (destroyField) {
      destroyField.value = "1"
      row.classList.add("hidden")
    } else {
      row.remove()
    }
  }
}
