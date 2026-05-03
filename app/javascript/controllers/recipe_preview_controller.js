import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["panel", "name", "meta", "description", "ingredients",
                    "steps", "stepText", "stepCounter", "stepNav", "stepPrev", "stepNext"]

  #steps = []
  #stepIndex = 0
  #hideTimer = null

  show(event) {
    clearTimeout(this.#hideTimer)

    const card = event.currentTarget
    const d = card.dataset

    this.nameTarget.textContent = d.recipeName

    const parts = []
    if (d.recipePrepTime) parts.push(d.recipePrepTime + " min")
    if (d.recipeServings)  parts.push(d.recipeServings + " servings")
    this.metaTarget.textContent = parts.join(" · ")

    const desc = d.recipeDescription || ""
    this.descriptionTarget.textContent = desc
    this.descriptionTarget.classList.toggle("hidden", !desc)

    const ingredients = JSON.parse(d.recipeIngredients || "[]")
    this.ingredientsTarget.innerHTML = ingredients
      .map(i => `<li class="flex justify-between gap-4">
        <span>${i.name}</span>
        <span class="text-gray-400 dark:text-gray-500 shrink-0">${i.qty} ${i.unit}</span>
      </li>`)
      .join("")

    this.#steps = JSON.parse(d.recipeSteps || "[]")
    this.#stepIndex = 0

    if (this.#steps.length > 0) {
      this.stepsTarget.classList.remove("hidden")
      this.#renderStep()
    } else {
      this.stepsTarget.classList.add("hidden")
    }

    this._position(card)
    this.panelTarget.classList.remove("opacity-0", "pointer-events-none")
    this.panelTarget.classList.add("opacity-100")
  }

  scheduleHide() {
    this.#hideTimer = setTimeout(() => this._doHide(), 120)
  }

  cancelHide() {
    clearTimeout(this.#hideTimer)
  }

  _doHide() {
    this.panelTarget.classList.add("opacity-0", "pointer-events-none")
    this.panelTarget.classList.remove("opacity-100")
  }

  prevStep() {
    if (this.#stepIndex > 0) { this.#stepIndex--; this.#renderStep() }
  }

  nextStep() {
    if (this.#stepIndex < this.#steps.length - 1) { this.#stepIndex++; this.#renderStep() }
  }

  #renderStep() {
    const total = this.#steps.length
    const i     = this.#stepIndex

    this.stepTextTarget.textContent = this.#steps[i]

    // single block → hide nav controls, show plain text only
    if (total === 1) {
      this.stepNavTarget.classList.add("hidden")
    } else {
      this.stepNavTarget.classList.remove("hidden")
      this.stepCounterTarget.textContent = `${i + 1} / ${total}`
      this.stepPrevTarget.disabled = i === 0
      this.stepNextTarget.disabled = i === total - 1
    }
  }

  _position(card) {
    const panel   = this.panelTarget
    const r       = card.getBoundingClientRect()
    const pw      = 320
    const gap     = 12
    const scrollY = window.scrollY

    panel.style.left = (r.right + pw + gap < window.innerWidth)
      ? (r.right + gap) + "px"
      : Math.max(8, r.left - pw - gap) + "px"

    const top = Math.min(
      r.top + scrollY,
      scrollY + window.innerHeight - panel.offsetHeight - 16
    )
    panel.style.top = Math.max(scrollY + 8, top) + "px"
  }
}
