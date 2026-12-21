import { Controller } from "@hotwired/stimulus"

// Асинхронный скролл колонок: при прокрутке левая и правая колонки уезжают вверх
// быстрее страницы, средняя — вниз. Когда блок в середине экрана, колонки стоят
// ровно как в макете. Только на десктопе.
export default class extends Controller {
  static targets = ["column"]

  connect() {
    this.desktop = window.matchMedia("(min-width: 1024px)")
    this.reduceMotion = window.matchMedia("(prefers-reduced-motion: reduce)")

    this.update = this.update.bind(this)
    this.schedule = () => {
      if (!this.ticking) {
        this.ticking = true
        requestAnimationFrame(this.update)
      }
    }
    window.addEventListener("scroll", this.schedule, { passive: true })
    window.addEventListener("resize", this.schedule)
    this.update()
  }

  disconnect() {
    window.removeEventListener("scroll", this.schedule)
    window.removeEventListener("resize", this.schedule)
  }

  update() {
    this.ticking = false

    if (!this.desktop.matches || this.reduceMotion.matches) {
      this.columnTargets.forEach((column) => (column.style.transform = ""))
      return
    }

    const rect = this.element.getBoundingClientRect()
    const viewport = window.innerHeight
    // 0 — блок только показался снизу, 1 — ушёл за верх экрана
    const progress = Math.min(Math.max((viewport - rect.top) / (viewport + rect.height), 0), 1)
    const range = (this.element.clientWidth / 1335) * 240
    const shift = (progress - 0.5) * range

    this.columnTargets.forEach((column, index) => {
      const direction = index % 2 === 1 ? 1 : -1
      column.style.transform = `translate3d(0, ${direction * shift}px, 0)`
    })
  }
}
