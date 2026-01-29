import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["form", "element", "button", "buttonText", "spinner", "message"]
  static values = {
    publishableKey: String,
    createIntentUrl: String,
    successUrl: String
  }

  connect() {
    this.initializeStripe()
  }

  async initializeStripe() {
    if (!this.publishableKeyValue) {
      this.showMessage("Payment configuration error. Please contact support.")
      return
    }

    // Initialize Stripe
    this.stripe = Stripe(this.publishableKeyValue)

    // Create PaymentIntent via our API
    try {
      const response = await fetch(this.createIntentUrlValue, {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          "X-CSRF-Token": this.csrfToken
        }
      })

      const data = await response.json()

      if (data.error) {
        this.showMessage(data.error)
        return
      }

      this.clientSecret = data.client_secret
      this.paymentId = data.payment_id

      // Create Elements
      const appearance = {
        theme: "stripe",
        variables: {
          colorPrimary: "#7A9E7E",
          colorBackground: "#ffffff",
          colorText: "#2D3B2E",
          colorDanger: "#B91C1C",
          fontFamily: "'Source Sans 3', -apple-system, BlinkMacSystemFont, sans-serif",
          borderRadius: "10px"
        }
      }

      this.elements = this.stripe.elements({
        clientSecret: this.clientSecret,
        appearance
      })

      const paymentElement = this.elements.create("payment")
      paymentElement.mount(this.elementTarget)

    } catch (error) {
      console.error("Stripe initialization error:", error)
      this.showMessage("Unable to initialize payment. Please try again.")
    }
  }

  async submit(event) {
    event.preventDefault()

    if (!this.stripe || !this.elements) {
      return
    }

    this.setLoading(true)

    try {
      const { error } = await this.stripe.confirmPayment({
        elements: this.elements,
        confirmParams: {
          return_url: `${this.successUrlValue}?payment_id=${this.paymentId}`
        }
      })

      // This point will only be reached if there's an immediate error
      if (error) {
        if (error.type === "card_error" || error.type === "validation_error") {
          this.showMessage(error.message)
        } else {
          this.showMessage("An unexpected error occurred. Please try again.")
        }
      }
    } catch (error) {
      console.error("Payment confirmation error:", error)
      this.showMessage("Payment failed. Please try again.")
    }

    this.setLoading(false)
  }

  showMessage(text) {
    this.messageTarget.textContent = text
    this.messageTarget.style.display = "block"
  }

  setLoading(isLoading) {
    this.buttonTarget.disabled = isLoading

    if (isLoading) {
      this.buttonTextTarget.style.display = "none"
      this.spinnerTarget.style.display = "inline"
    } else {
      this.buttonTextTarget.style.display = "inline"
      this.spinnerTarget.style.display = "none"
    }
  }

  get csrfToken() {
    return document.querySelector('meta[name="csrf-token"]')?.content || ""
  }
}
