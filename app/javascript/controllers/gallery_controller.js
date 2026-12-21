import { Controller } from "@hotwired/stimulus"

// Галерея карточки вещи: клик по миниатюре ставит её фото в большое окно,
// а сама миниатюра становится полупрозрачной.
export default class extends Controller {
  static targets = ["main", "thumb"]

  select({ currentTarget, params: { url } }) {
    if (currentTarget.classList.contains("is-active")) return

    this.thumbTargets.forEach((thumb) => {
      const active = thumb === currentTarget
      thumb.classList.toggle("is-active", active)
      thumb.setAttribute("aria-pressed", String(active))
    })

    const main = this.mainTarget
    main.classList.add("is-changing")
    const swap = () => {
      main.src = url
      main.decode().catch(() => {}).finally(() => main.classList.remove("is-changing"))
    }
    window.matchMedia("(prefers-reduced-motion: reduce)").matches ? swap() : setTimeout(swap, 200)
  }
}
