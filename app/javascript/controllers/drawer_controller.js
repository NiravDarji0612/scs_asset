import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["panel"]

  connect() {
    this._onKey = (e) => { if (e.key === "Escape") this.close() }
    document.addEventListener("keydown", this._onKey)
  }
  disconnect() { document.removeEventListener("keydown", this._onKey) }
  close() {
    this.element.classList.add("animate-fade-out")
    setTimeout(() => this.element.remove(), 150)
  }
}
