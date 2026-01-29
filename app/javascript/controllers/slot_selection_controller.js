import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["slot"]

  connect() {
    // Add hover effects to slots
    this.slotTargets.forEach(slot => {
      slot.addEventListener("mouseenter", () => this.highlight(slot))
      slot.addEventListener("mouseleave", () => this.unhighlight(slot))
    })
  }

  highlight(slot) {
    if (!slot.classList.contains("selected")) {
      slot.style.borderColor = "var(--color-sage)"
      slot.style.background = "var(--color-sage-light)"
    }
  }

  unhighlight(slot) {
    if (!slot.classList.contains("selected")) {
      slot.style.borderColor = ""
      slot.style.background = ""
    }
  }

  select(event) {
    // Remove selected from all slots
    this.slotTargets.forEach(slot => {
      slot.classList.remove("selected")
      slot.style.borderColor = ""
      slot.style.background = ""
    })

    // Add selected to clicked slot
    event.currentTarget.classList.add("selected")
  }
}
