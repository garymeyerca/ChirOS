import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["toggle", "content"]

  toggle() {
    if (this.hasContentTarget) {
      this.contentTarget.style.display = this.toggleTarget.checked ? "" : "none"
    }
  }
}
