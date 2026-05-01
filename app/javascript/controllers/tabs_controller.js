import { Controller } from "@hotwired/stimulus"

// Simple tab switcher.
// Usage:
//   data-controller="tabs"                         — wrapper element
//   data-tabs-target="tab"  data-tab-panel="id"    — tab button
//   data-tabs-target="panel" data-panel-id="id"    — panel element
//
// Active tab gets: bg-white text-emerald-700 shadow-sm
// Inactive tab gets: text-gray-600 hover:text-gray-800
export default class extends Controller {
  static targets = ["tab", "panel"]

  connect() {
    // Activate the first tab on connect
    this.showPanel(this.panelTargets[0]?.dataset.panelId)
  }

  show(event) {
    const panelId = event.currentTarget.dataset.tabPanel
    this.showPanel(panelId)
  }

  showPanel(panelId) {
    if (!panelId) return

    this.tabTargets.forEach(tab => {
      const isActive = tab.dataset.tabPanel === panelId
      tab.classList.toggle("bg-white", isActive)
      tab.classList.toggle("text-emerald-700", isActive)
      tab.classList.toggle("shadow-sm", isActive)
      tab.classList.toggle("text-gray-600", !isActive)
      tab.classList.toggle("hover:text-gray-800", !isActive)
    })

    this.panelTargets.forEach(panel => {
      panel.classList.toggle("hidden", panel.dataset.panelId !== panelId)
    })
  }
}
