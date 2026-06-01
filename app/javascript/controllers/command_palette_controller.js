import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["root", "input", "list", "item"]

  connect() {
    this._onKey = (e) => {
      if ((e.metaKey || e.ctrlKey) && e.key.toLowerCase() === "k") {
        e.preventDefault(); this.open()
      } else if (e.key === "Escape" && !this.rootTarget.classList.contains("hidden")) {
        this.close()
      }
    }
    document.addEventListener("keydown", this._onKey)
    this.activeIndex = 0
  }
  disconnect() { document.removeEventListener("keydown", this._onKey) }

  open() {
    this.rootTarget.classList.remove("hidden")
    requestAnimationFrame(() => this.inputTarget.focus())
    this.activeIndex = 0
    this._highlight()
  }
  close()  { this.rootTarget.classList.add("hidden"); this.inputTarget.value = ""; this.filter() }

  filter() {
    const q = this.inputTarget.value.toLowerCase()
    let firstVisible = -1
    this.itemTargets.forEach((el, i) => {
      const match = !q || el.dataset.label.includes(q)
      el.classList.toggle("hidden", !match)
      if (match && firstVisible === -1) firstVisible = i
    })
    this.activeIndex = firstVisible
    this._highlight()
  }

  nav(e) {
    const visible = this.itemTargets.filter(el => !el.classList.contains("hidden"))
    if (e.key === "ArrowDown") {
      e.preventDefault()
      const cur = visible.findIndex(el => this.itemTargets.indexOf(el) === this.activeIndex)
      const next = visible[Math.min(cur + 1, visible.length - 1)]
      this.activeIndex = this.itemTargets.indexOf(next); this._highlight()
    } else if (e.key === "ArrowUp") {
      e.preventDefault()
      const cur = visible.findIndex(el => this.itemTargets.indexOf(el) === this.activeIndex)
      const prev = visible[Math.max(cur - 1, 0)]
      this.activeIndex = this.itemTargets.indexOf(prev); this._highlight()
    } else if (e.key === "Enter") {
      e.preventDefault(); this.go()
    }
  }

  _highlight() {
    this.itemTargets.forEach((el, i) => el.classList.toggle("bg-surface-100", i === this.activeIndex))
  }

  go(e) {
    const el = e ? e.currentTarget : this.itemTargets[this.activeIndex]
    if (el && el.dataset.href) window.Turbo ? Turbo.visit(el.dataset.href) : (window.location = el.dataset.href)
    this.close()
  }
}
