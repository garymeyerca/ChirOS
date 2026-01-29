import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["sidebar", "overlay"]

  toggle() {
    this.sidebarTarget.classList.toggle("open")
    this.overlayTarget.classList.toggle("open")
    document.body.style.overflow = this.sidebarTarget.classList.contains("open") ? "hidden" : ""
  }

  close() {
    this.sidebarTarget.classList.remove("open")
    this.overlayTarget.classList.remove("open")
    document.body.style.overflow = ""
  }

  // Close on escape key
  connect() {
    this.handleEscape = (e) => {
      if (e.key === "Escape" && this.sidebarTarget.classList.contains("open")) {
        this.close()
      }
    }
    document.addEventListener("keydown", this.handleEscape)
  }

  disconnect() {
    document.removeEventListener("keydown", this.handleEscape)
  }
}
