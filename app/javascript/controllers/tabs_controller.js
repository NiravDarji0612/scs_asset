import { Controller } from "@hotwired/stimulus"
export default class extends Controller {
  static targets = ["tab", "panel"]
  select(e) {
    const idx = this.tabTargets.indexOf(e.currentTarget)
    this.tabTargets.forEach((t, i) => {
      t.classList.toggle("text-brand-700", i === idx)
      t.classList.toggle("border-brand-600", i === idx)
      t.classList.toggle("text-surface-500", i !== idx)
      t.classList.toggle("border-transparent", i !== idx)
    })
    this.panelTargets.forEach((p, i) => p.classList.toggle("hidden", i !== idx))
  }
}
