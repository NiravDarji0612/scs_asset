import { Controller } from "@hotwired/stimulus"

// Generic timer for tracking work sessions on a task page.
export default class extends Controller {
  static targets = ["display", "startBtn", "stopBtn"]
  static values  = { startedAt: Number }

  connect() {
    if (this.startedAtValue > 0) this.start()
  }

  start() {
    this.startedAtValue = Date.now()
    this.startBtnTarget?.classList.add("hidden")
    this.stopBtnTarget?.classList.remove("hidden")
    this.interval = setInterval(() => this.tick(), 1000)
  }

  stop() {
    clearInterval(this.interval)
    this.startBtnTarget?.classList.remove("hidden")
    this.stopBtnTarget?.classList.add("hidden")
  }

  tick() {
    const seconds = Math.floor((Date.now() - this.startedAtValue) / 1000)
    const h = String(Math.floor(seconds / 3600)).padStart(2, "0")
    const m = String(Math.floor((seconds % 3600) / 60)).padStart(2, "0")
    const s = String(seconds % 60).padStart(2, "0")
    if (this.hasDisplayTarget) this.displayTarget.textContent = `${h}:${m}:${s}`
  }
}
