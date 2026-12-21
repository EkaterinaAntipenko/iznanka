import { Controller } from "@hotwired/stimulus"

// Свой курсор: чёрная точка вместо стрелки. Над ссылками и кнопками плавно
// раздувается, цвет инвертируется через mix-blend-mode (см. cursor.css).
// Работает только с мышью — на тач-экранах точка не нужна.
const HOVER_TARGETS = "a, button, summary, label, select, [role='button'], [data-cursor='grow']"

export default class extends Controller {
  connect() {
    this.finePointer = window.matchMedia("(hover: hover) and (pointer: fine)")
    if (!this.finePointer.matches) return

    this.onMove = this.onMove.bind(this)
    this.onDown = () => this.element.classList.add("is-pressed")
    this.onUp = () => this.element.classList.remove("is-pressed")
    this.onLeave = (event) => {
      if (!event.relatedTarget) document.documentElement.classList.remove("has-cursor")
    }

    document.addEventListener("pointermove", this.onMove, { passive: true })
    document.addEventListener("pointerdown", this.onDown)
    document.addEventListener("pointerup", this.onUp)
    document.addEventListener("mouseout", this.onLeave)
  }

  disconnect() {
    if (!this.onMove) return
    document.removeEventListener("pointermove", this.onMove)
    document.removeEventListener("pointerdown", this.onDown)
    document.removeEventListener("pointerup", this.onUp)
    document.removeEventListener("mouseout", this.onLeave)
    document.documentElement.classList.remove("has-cursor")
  }

  onMove(event) {
    if (event.pointerType !== "mouse") return

    document.documentElement.classList.add("has-cursor")
    this.element.style.translate = `${event.clientX}px ${event.clientY}px`

    const target = event.target instanceof Element ? event.target.closest(HOVER_TARGETS) : null
    this.element.classList.toggle("is-hovering", Boolean(target))
  }
}
