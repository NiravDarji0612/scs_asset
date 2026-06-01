import { Controller } from "@hotwired/stimulus"
import Sortable from "sortablejs"

export default class extends Controller {
  static targets = ["column"]

  connect() {
    this.sortables = this.columnTargets.map((col) =>
      Sortable.create(col, {
        group: "tasks",
        animation: 180,
        ghostClass: "kanban-ghost",
        forceFallback: true,
        onEnd: (e) => this.onEnd(e),
      })
    )
  }

  async onEnd(e) {
    const card = e.item
    const newStatus = e.to.dataset.status
    const newPosition = e.newIndex
    const url = card.dataset.moveUrl
    const token = document.querySelector('meta[name="csrf-token"]').content

    try {
      await fetch(url, {
        method: "PATCH",
        headers: { "Content-Type": "application/json", "X-CSRF-Token": token, "Accept": "application/json" },
        body: JSON.stringify({ status: newStatus, position: newPosition })
      })
      card.classList.add("ring-2","ring-brand-300")
      setTimeout(() => card.classList.remove("ring-2","ring-brand-300"), 400)
    } catch (err) { console.error(err) }
  }
}
