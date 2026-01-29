import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    this.autoSelectTimezone()
    this.animateProgress()
  }

  autoSelectTimezone() {
    const timezoneSelect = document.querySelector('select[name*="timezone"]')
    if (!timezoneSelect || timezoneSelect.value) return

    // Try to detect user's timezone
    const userTimezone = Intl.DateTimeFormat().resolvedOptions().timeZone

    // Map common browser timezones to Rails timezone names
    const timezoneMap = {
      'America/New_York': 'Eastern Time (US & Canada)',
      'America/Chicago': 'Central Time (US & Canada)',
      'America/Denver': 'Mountain Time (US & Canada)',
      'America/Los_Angeles': 'Pacific Time (US & Canada)',
      'America/Anchorage': 'Alaska',
      'Pacific/Honolulu': 'Hawaii'
    }

    const railsTimezone = timezoneMap[userTimezone]
    if (railsTimezone) {
      // Find and select the matching option
      for (const option of timezoneSelect.options) {
        if (option.text.includes(railsTimezone) || option.value === userTimezone) {
          timezoneSelect.value = option.value
          break
        }
      }
    }
  }

  animateProgress() {
    const progressFill = document.querySelector('.progress-fill')
    if (!progressFill) return

    const targetWidth = progressFill.style.width
    progressFill.style.width = '0%'

    requestAnimationFrame(() => {
      progressFill.style.transition = 'width 0.5s ease-out'
      progressFill.style.width = targetWidth
    })
  }
}
