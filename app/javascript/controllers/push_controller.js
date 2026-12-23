import { Controller } from "@hotwired/stimulus"
// Firebase Cloud Messaging web push. Requires FIREBASE_WEB_CONFIG, FIREBASE_VAPID_KEY and FCM_SERVICE_ACCOUNT_JSON on the server.
export default class extends Controller {
  static values = { enabled: Boolean, config: String, vapid: String }

  async enable(e) {
    e?.preventDefault()
    if (!this.enabledValue) return alert("Push notifications are not configured on this server yet.")
    if (!("serviceWorker" in navigator) || !("Notification" in window)) return alert("This browser does not support push notifications.")
    if ((await Notification.requestPermission()) !== "granted") return
    const { initializeApp } = await import("https://www.gstatic.com/firebasejs/10.12.2/firebase-app.js")
    const { getMessaging, getToken } = await import("https://www.gstatic.com/firebasejs/10.12.2/firebase-messaging.js")
    const app = initializeApp(JSON.parse(this.configValue))
    const reg = await navigator.serviceWorker.register("/firebase-messaging-sw.js")
    const token = await getToken(getMessaging(app), { vapidKey: this.vapidValue, serviceWorkerRegistration: reg })
    if (token) await fetch("/device_tokens", { method: "POST", headers: { "Content-Type": "application/json", "X-CSRF-Token": document.querySelector("meta[name=csrf-token]").content }, body: JSON.stringify({ token, platform: "web" }) })
    alert("Push notifications enabled on this device.")
  }
}
