import { Controller } from "@hotwired/stimulus"
import { createConsumer } from "@rails/actioncable"

// Real-time chat. Messages arrive via Turbo Streams (appended into #messages); this controller adds
// typing/presence signals over ActionCable, file + voice sending, read receipts and scrolling.
export default class extends Controller {
  static targets = ["list", "form", "input", "file", "preview", "previewName", "typing", "online", "mic", "send"]
  static values = { id: Number, viewer: String, open: Boolean, readUrl: String, submitUrl: String }

  connect() {
    this.scrollDown(true)
    this.lastTypingSent = 0
    this.recorder = null
    this.observer = new MutationObserver(() => this.onNewMessage())
    this.observer.observe(this.listTarget, { childList: true })
    this.consumer = createConsumer()
    this.sub = this.consumer.subscriptions.create({ channel: "ChatChannel", consultation_id: this.idValue }, {
      received: (d) => this.signal(d),
      connected: () => this.markRead()
    })
    this.visHandler = () => { if (!document.hidden) this.markRead() }
    document.addEventListener("visibilitychange", this.visHandler)
    if (this.hasInputTarget) this.autosize()
  }

  disconnect() {
    this.observer?.disconnect(); this.sub?.unsubscribe(); this.consumer?.disconnect()
    document.removeEventListener("visibilitychange", this.visHandler)
    clearTimeout(this.typingTimer); this.stopStream()
  }

  // ----- signals -----
  signal(d) {
    if (d.role === this.viewerValue) return
    if (d.type === "hello") { this.sub.perform("present"); this.setOnline(true) }
    else if (d.type === "present") this.setOnline(true)
    else if (d.type === "bye") { this.setOnline(false); this.showTyping(false) }
    else if (d.type === "typing") { this.setOnline(true); this.showTyping(true); clearTimeout(this.typingTimer); this.typingTimer = setTimeout(() => this.showTyping(false), 3000) }
  }
  setOnline(on) { if (this.hasOnlineTarget) { this.onlineTarget.classList.toggle("on", on); this.onlineTarget.nextElementSibling.textContent = on ? "online" : "offline" } }
  showTyping(on) { if (this.hasTypingTarget) this.typingTarget.textContent = on ? "typing…" : "" }
  typing() {
    this.autosize()
    const now = Date.now()
    if (now - this.lastTypingSent > 2000) { this.lastTypingSent = now; this.sub.perform("typing") }
  }

  // ----- messages -----
  onNewMessage() {
    this.scrollDown()
    this.showTyping(false)
    const last = this.listTarget.lastElementChild
    if (last && last.dataset.role !== this.viewerValue && last.dataset.role !== "system") this.markRead()
  }
  scrollDown(instant = false) { this.listTarget.scrollTo({ top: this.listTarget.scrollHeight, behavior: instant ? "auto" : "smooth" }) }
  markRead() {
    if (document.hidden || !this.readUrlValue) return
    fetch(this.readUrlValue, { method: "POST", headers: { "X-CSRF-Token": this.csrf }, credentials: "same-origin" })
  }
  get csrf() { return document.querySelector("meta[name=csrf-token]").content }
  autosize() { const t = this.inputTarget; t.style.height = "auto"; t.style.height = Math.min(t.scrollHeight, 120) + "px" }

  keydown(e) { if (e.key === "Enter" && !e.shiftKey && window.matchMedia("(min-width: 900px)").matches) { e.preventDefault(); this.submit(e) } }

  async submit(e) {
    e?.preventDefault()
    const body = this.inputTarget.value.trim()
    const file = this.fileTarget.files[0]
    if (!body && !file) return
    const fd = new FormData()
    fd.append("message[body]", body)
    if (file) fd.append("message[file]", file)
    await this.send(fd)
  }

  async send(fd) {
    this.sendTarget.disabled = true
    try {
      const res = await fetch(this.submitUrlValue, { method: "POST", headers: { "X-CSRF-Token": this.csrf, "Accept": "application/json" }, body: fd, credentials: "same-origin" })
      const data = await res.json().catch(() => ({}))
      if (!res.ok) throw new Error(data.error || "Could not send")
      this.inputTarget.value = ""; this.autosize(); this.clearFile()
    } catch (err) { alert(err.message) } finally { this.sendTarget.disabled = false }
  }

  // ----- attachments -----
  pick() { this.fileTarget.click() }
  picked() {
    const f = this.fileTarget.files[0]
    if (!f) return this.clearFile()
    this.previewNameTarget.textContent = `${f.name} (${Math.round(f.size / 1024)} KB)`
    this.previewTarget.classList.remove("hidden")
  }
  clearFile() { this.fileTarget.value = ""; this.previewTarget.classList.add("hidden") }

  // ----- voice -----
  async toggleRecord() {
    if (this.recorder) return this.recorder.stop()
    if (!navigator.mediaDevices?.getUserMedia || typeof MediaRecorder === "undefined") return alert("Voice recording isn't supported in this browser.")
    try { this.stream = await navigator.mediaDevices.getUserMedia({ audio: true }) } catch (_) { return alert("Microphone permission was denied.") }
    const type = ["audio/webm;codecs=opus", "audio/webm", "audio/mp4", "audio/ogg"].find((t) => MediaRecorder.isTypeSupported(t)) || ""
    const chunks = []
    this.recorder = new MediaRecorder(this.stream, type ? { mimeType: type } : undefined)
    this.recorder.ondataavailable = (ev) => ev.data.size && chunks.push(ev.data)
    this.recorder.onstop = async () => {
      clearTimeout(this.recLimit); this.micTarget.classList.remove("rec"); this.stopStream()
      const mime = (this.recorder.mimeType || type || "audio/webm").split(";")[0]
      this.recorder = null
      const blob = new Blob(chunks, { type: mime })
      if (blob.size < 1500) return
      const fd = new FormData(); fd.append("message[file]", new File([blob], `voice.${mime.split("/")[1]}`, { type: mime }))
      await this.send(fd)
    }
    this.recorder.start()
    this.micTarget.classList.add("rec")
    this.recLimit = setTimeout(() => this.recorder?.stop(), 5 * 60 * 1000)
  }
  stopStream() { this.stream?.getTracks().forEach((t) => t.stop()); this.stream = null }
}
