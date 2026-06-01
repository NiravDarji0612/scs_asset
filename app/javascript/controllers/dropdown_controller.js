import { Controller } from "@hotwired/stimulus"
export default class extends Controller {
  static targets = ["menu"]
  toggle() { this.menuTarget.classList.toggle("hidden") }
  hide(e)  { if (!this.element.contains(e.target)) this.menuTarget.classList.add("hidden") }
  connect() { this._click = this.hide.bind(this); document.addEventListener("click", this._click) }
  disconnect() { document.removeEventListener("click", this._click) }
}
