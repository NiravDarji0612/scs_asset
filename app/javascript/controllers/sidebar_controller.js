import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["panel", "label"]
  static values  = { collapsed: Boolean }

  toggle() {
    this.collapsedValue = !this.collapsedValue
    this.panelTargets.forEach(p => p.classList.toggle("hidden"))
  }
}
