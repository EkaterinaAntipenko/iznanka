import { Controller } from "@hotwired/stimulus"

// Оглавление статьи и страницы «О бренде».
// Клик: тире у пункта → скролл, чтобы раздел встал чуть выше середины экрана →
// заголовок раздела на секунду заливается чёрным. При обычном скролле тире
// само переходит к разделу, который сейчас посередине экрана.
const FLASH_MS = 1000

export default class extends Controller {
  static targets = ["nav", "link", "section"]

  connect() {
    this.reduceMotion = window.matchMedia("(prefers-reduced-motion: reduce)")
    this.spy = this.spy.bind(this)
    this.schedule = () => {
      if (this.ticking) return
      this.ticking = true
      requestAnimationFrame(this.spy)
    }
    window.addEventListener("scroll", this.schedule, { passive: true })
    window.addEventListener("resize", this.schedule)
    this.spy()
  }

  disconnect() {
    window.removeEventListener("scroll", this.schedule)
    window.removeEventListener("resize", this.schedule)
    clearTimeout(this.unlockTimer)
    clearTimeout(this.flashTimer)
  }

  go(event) {
    event.preventDefault()
    const link = event.currentTarget
    const id = link.hash.slice(1)
    const section = document.getElementById(id)
    if (!section) return

    this.activate(link)
    history.replaceState(null, "", `#${id}`)

    const heading = section.querySelector("[data-toc-heading]")
    const anchor = heading || section
    const top = anchor.getBoundingClientRect().top + window.scrollY - window.innerHeight * 0.4
    const smooth = !this.reduceMotion.matches

    // пока страница едет к разделу, подсветку пунктов по скроллу не трогаем
    this.locked = true
    window.scrollTo({ top: Math.max(top, 0), behavior: smooth ? "smooth" : "auto" })

    const arrive = () => {
      window.removeEventListener("scrollend", arrive)
      clearTimeout(this.unlockTimer)
      this.locked = false
      if (heading) this.flash(heading)
    }
    if (smooth && "onscrollend" in window) {
      window.addEventListener("scrollend", arrive)
      this.unlockTimer = setTimeout(arrive, 1500)
    } else {
      this.unlockTimer = setTimeout(arrive, smooth ? 700 : 0)
    }
  }

  flash(heading) {
    clearTimeout(this.flashTimer)
    this.element.querySelectorAll(".is-flash").forEach((el) => el.classList.remove("is-flash"))
    heading.classList.add("is-flash")
    this.flashTimer = setTimeout(() => heading.classList.remove("is-flash"), FLASH_MS)
  }

  spy() {
    this.ticking = false
    if (this.locked || this.linkTargets.length === 0) return

    const middle = window.innerHeight / 2
    const ids = this.linkTargets.map((link) => link.hash.slice(1))
    let current = this.linkTargets[0]

    this.sectionTargets.forEach((section) => {
      const index = ids.indexOf(section.id)
      if (index !== -1 && section.getBoundingClientRect().top <= middle) current = this.linkTargets[index]
    })

    this.activate(current)
  }

  activate(link) {
    if (link === this.current) return
    this.current = link
    this.linkTargets.forEach((item) => item.classList.toggle("is-active", item === link))

    // на телефоне оглавление — строка с прокруткой: держим активный пункт на виду
    if (this.hasNavTarget && this.navTarget.scrollWidth > this.navTarget.clientWidth) {
      this.navTarget.scrollTo({
        left: link.offsetLeft - 16,
        behavior: this.reduceMotion.matches ? "auto" : "smooth"
      })
    }
  }
}
