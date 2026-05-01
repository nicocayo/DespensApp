import { Controller } from "@hotwired/stimulus"

// Quantity stepper with + / - buttons.
// Usage:
//   data-controller="quantity"
//   data-quantity-value-value="5"   — initial numeric value
//   data-quantity-target="display"  — element that shows the current value
//   data-action="quantity#increment" — on the + button
//   data-action="quantity#decrement" — on the - button
//
// Optionally wire to a hidden input via data-quantity-input-id="input_id"
// so the value is submitted with the form.
export default class extends Controller {
  static targets = ["display"]
  static values  = { value: Number, min: { type: Number, default: 0 }, step: { type: Number, default: 1 } }

  connect() {
    this.render()
  }

  increment(event) {
    event.preventDefault()
    this.valueValue = this.valueValue + this.stepValue
    this.render()
  }

  decrement(event) {
    event.preventDefault()
    const next = this.valueValue - this.stepValue
    if (next < this.minValue) return
    this.valueValue = next
    this.render()
  }

  render() {
    if (this.hasDisplayTarget) {
      this.displayTarget.textContent = this.valueValue
    }

    // Sync a hidden/number input if one is referenced
    const inputId = this.element.dataset.quantityInputId
    if (inputId) {
      const input = document.getElementById(inputId)
      if (input) input.value = this.valueValue
    }
  }
}
