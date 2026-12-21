import { Controller } from "@hotwired/stimulus"

// Раскрывающийся блок карточки вещи. По умолчанию открыт, как в макете.
// У закрытого блока справа «+»; клик по раскрытому блоку (в любом месте) сворачивает его.
export default class extends Controller {
  static targets = ["button", "body"]

  toggle(event) {
    // выделение текста мышью не должно сворачивать блок
    if (window.getSelection()?.toString()) return
    if (event.target.closest("a")) return

    const open = !this.element.classList.contains("is-open")
    this.element.classList.toggle("is-open", open)
    this.buttonTarget.setAttribute("aria-expanded", String(open))
    this.bodyTarget.inert = !open
  }
}
