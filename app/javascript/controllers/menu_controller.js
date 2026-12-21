import { Controller } from "@hotwired/stimulus"

// Мобильное меню-бургер. Модальный <dialog> рисуется в верхнем слое браузера,
// поэтому ему не мешает container-type у .iz-site (с ним position: fixed не работает).
// Закрывается крестиком, клавишей Esc, тапом по фону и при переходе на другую страницу.
export default class extends Controller {
  static targets = ["button", "dialog"]

  connect() {
    this.beforeCache = () => this.close()
    document.addEventListener("turbo:before-cache", this.beforeCache)

    // на десктопе меню нет: если окно растянули с открытым меню — закрываем,
    // иначе невидимое модальное окно заблокирует страницу
    this.desktop = window.matchMedia("(min-width: 1024px)")
    this.onBreakpoint = () => { if (this.desktop.matches) this.close() }
    this.desktop.addEventListener("change", this.onBreakpoint)
  }

  disconnect() {
    document.removeEventListener("turbo:before-cache", this.beforeCache)
    this.desktop.removeEventListener("change", this.onBreakpoint)
  }

  open() {
    if (this.dialogTarget.open) return
    this.dialogTarget.showModal()
    this.buttonTarget.setAttribute("aria-expanded", "true")
  }

  close() {
    if (this.dialogTarget.open) this.dialogTarget.close()
  }

  // событие close у <dialog>: сюда попадаем и после Esc
  closed() {
    this.buttonTarget.setAttribute("aria-expanded", "false")
  }

  // клик по самому <dialog>, а не по его содержимому, — это клик по фону
  backdrop(event) {
    if (event.target === this.dialogTarget) this.close()
  }
}
