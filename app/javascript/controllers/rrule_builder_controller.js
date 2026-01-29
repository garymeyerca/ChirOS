import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["field", "frequency", "weekday", "toggle"]

  connect() {
    this.initializeFromExistingValue()
  }

  toggle() {
    this.updateRrule()
  }

  update() {
    this.updateRrule()
  }

  updateRrule() {
    if (!this.hasToggleTarget || !this.toggleTarget.checked) {
      this.fieldTarget.value = ''
      return
    }

    const freq = this.frequencyTarget.value
    let rrule = 'FREQ=' + freq

    if (freq === 'WEEKLY') {
      const selectedDays = this.weekdayTargets
        .filter(cb => cb.checked)
        .map(cb => cb.value)
      if (selectedDays.length > 0) {
        rrule += ';BYDAY=' + selectedDays.join(',')
      }
    }

    this.fieldTarget.value = rrule
  }

  initializeFromExistingValue() {
    if (!this.hasFieldTarget || !this.fieldTarget.value) return

    const parts = this.fieldTarget.value.split(';')
    parts.forEach(part => {
      const [key, value] = part.split('=')
      if (key === 'FREQ' && this.hasFrequencyTarget) {
        this.frequencyTarget.value = value
      } else if (key === 'BYDAY') {
        const days = value.split(',')
        this.weekdayTargets.forEach(cb => {
          cb.checked = days.includes(cb.value)
        })
      }
    })
  }

  submitForm(event) {
    this.updateRrule()
  }
}
