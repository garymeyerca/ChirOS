import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["slot"]

  connect() {
    this.slotTargets.forEach(slot => {
      slot.addEventListener("mouseenter", () => this.highlight(slot))
      slot.addEventListener("mouseleave", () => this.unhighlight(slot))
    })
  }

  highlight(slot) {
    if (!slot.classList.contains("selected")) {
      slot.classList.add("slot-highlighted")
    }
  }

  unhighlight(slot) {
    if (!slot.classList.contains("selected")) {
      slot.classList.remove("slot-highlighted")
    }
  }

  select(event) {
    this.slotTargets.forEach(slot => {
      slot.classList.remove("selected", "slot-highlighted")
    })

    event.currentTarget.classList.add("selected")
  }
}
