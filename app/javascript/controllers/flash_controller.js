import { Controller } from "@hotwired/stimulus"
export default class extends Controller {
  connect() { this.timeout = setTimeout(() => this.dismiss(), 5000) }
  disconnect() { clearTimeout(this.timeout) }
  dismiss() { this.element.classList.add("opacity-0","transition","duration-200"); setTimeout(() => this.element.remove(), 200) }
}
