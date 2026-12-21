import { Controller } from "@hotwired/stimulus"

// Лого при наведении качается на ±10° «покадрово» — скачками, без плавного
// перехода, пока курсор на нём (по комментарию в макете).
const FRAME_MS = 180

export default class extends Controller {
  start() {
    if (this.timer || window.matchMedia("(prefers-reduced-motion: reduce)").matches) return

    let left = true
    const frame = () => {
      this.element.dataset.tilt = left ? "left" : "right"
      left = !left
    }
    frame()
    this.timer = setInterval(frame, FRAME_MS)
  }

  stop() {
    clearInterval(this.timer)
    this.timer = null
    delete this.element.dataset.tilt
  }

  disconnect() {
    this.stop()
  }
}
