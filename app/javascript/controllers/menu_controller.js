import { Controller } from "@hotwired/stimulus"
export default class extends Controller {
  static targets = ["panel", "scrim"]
  toggle() { this.panelTarget.classList.toggle("open"); this.scrimTarget.classList.toggle("hidden") }
  close() { this.panelTarget.classList.remove("open"); this.scrimTarget.classList.add("hidden") }
}
