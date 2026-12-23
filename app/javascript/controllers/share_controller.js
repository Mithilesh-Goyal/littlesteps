import { Controller } from "@hotwired/stimulus"
// Uses the native share sheet when available, otherwise copies the link.
export default class extends Controller {
  static values = { title: String, text: String, url: String }
  async share(e) {
    e.preventDefault()
    const url = this.urlValue || location.href
    if (navigator.share) { try { await navigator.share({ title: this.titleValue, text: this.textValue, url }) } catch (_) {} return }
    try { await navigator.clipboard.writeText(`${this.titleValue}\n${url}`); this.element.textContent = "Link copied ✓" } catch (_) { prompt("Copy this link", url) }
  }
}
