import { Controller } from "@hotwired/stimulus"
export default class extends Controller {
  connect() { this._key = (e) => { if (e.key === "Escape") this.close() }; document.addEventListener("keydown", this._key) }
  disconnect() { document.removeEventListener("keydown", this._key) }
  close() { this.element.remove() }
}
