import { Controller } from "@hotwired/stimulus"

// Ряд брендов на главной сам медленно едет влево. Для бесконечной ленты карточки дублируются.
// Десктоп: лента сдвигается transform'ом и стоит, пока на ней курсор.
// Телефон: лента едет прокруткой, поэтому её можно листать пальцем.
//   — зажатие останавливает ленту, пока палец на экране;
//   — тап по едущей ленте останавливает её (бренд при этом не открывается),
//     тап по стоящей — открывает бренд; тап мимо ленты запускает её снова.
const SPEED = 40 // px в секунду при ширине экрана 1916
const MOBILE_SPEED = 36 // px в секунду
const RESUME_DELAY = 1200 // после свайпа или зажатия лента ждёт, пока прокрутка успокоится

export default class extends Controller {
  static targets = ["track"]

  connect() {
    this.desktop = window.matchMedia("(min-width: 1024px)").matches
    this.reduceMotion = window.matchMedia("(prefers-reduced-motion: reduce)")
    if (this.reduceMotion.matches) return

    this.count = this.trackTarget.children.length
    Array.from(this.trackTarget.children).forEach((card) => {
      const copy = card.cloneNode(true)
      copy.setAttribute("aria-hidden", "true")
      copy.tabIndex = -1
      this.trackTarget.appendChild(copy)
    })

    this.offset = 0
    this.paused = false
    this.last = performance.now()

    if (this.desktop) {
      this.frame = requestAnimationFrame(this.tick)
    } else {
      this.connectTouch()
      this.frame = requestAnimationFrame(this.tickMobile)
    }
  }

  disconnect() {
    cancelAnimationFrame(this.frame)
    if (!this.count) return
    Array.from(this.trackTarget.children).slice(this.count).forEach((copy) => copy.remove())
    this.trackTarget.style.transform = ""
    if (!this.desktop) this.disconnectTouch()
  }

  // ---------- Десктоп ----------

  pause() {
    if (this.desktop) this.paused = true
  }

  play() {
    if (this.desktop) this.paused = false
  }

  tick = (now) => {
    const delta = Math.min(now - this.last, 64)
    this.last = now

    if (!this.paused) {
      const scale = this.element.clientWidth / 1916
      this.offset += (SPEED * scale * delta) / 1000
      // ширина первого набора карточек — когда он уехал целиком, начинаем сначала
      const loopWidth = this.trackTarget.scrollWidth / 2
      if (this.offset >= loopWidth) this.offset -= loopWidth
      this.trackTarget.style.transform = `translate3d(${-this.offset}px, 0, 0)`
    }

    this.frame = requestAnimationFrame(this.tick)
  }

  // ---------- Телефон ----------

  connectTouch() {
    this.holding = false
    this.resumeAt = 0
    this.offset = this.element.scrollLeft

    this.onDown = () => {
      this.wasMoving = !this.paused
      this.holding = true
    }
    this.onUp = () => {
      this.holding = false
      this.resumeAt = performance.now() + RESUME_DELAY
    }
    this.onClick = (event) => {
      // первый тап по едущей ленте только останавливает её
      if (this.wasMoving) {
        event.preventDefault()
        this.paused = true
      }
    }
    this.onOutside = (event) => {
      if (this.paused && !this.element.contains(event.target)) this.paused = false
    }
    this.onScroll = () => {
      // прокрутку сделал палец, а не лента: подхватываем позицию
      if (Math.abs(this.element.scrollLeft - Math.round(this.offset)) > 2) {
        this.offset = this.element.scrollLeft
        this.resumeAt = performance.now() + RESUME_DELAY
        this.wrap()
      }
    }

    this.element.addEventListener("pointerdown", this.onDown)
    this.element.addEventListener("pointerup", this.onUp)
    this.element.addEventListener("pointercancel", this.onUp)
    this.element.addEventListener("click", this.onClick, true)
    this.element.addEventListener("scroll", this.onScroll, { passive: true })
    document.addEventListener("pointerdown", this.onOutside)
  }

  disconnectTouch() {
    this.element.removeEventListener("pointerdown", this.onDown)
    this.element.removeEventListener("pointerup", this.onUp)
    this.element.removeEventListener("pointercancel", this.onUp)
    this.element.removeEventListener("click", this.onClick, true)
    this.element.removeEventListener("scroll", this.onScroll)
    document.removeEventListener("pointerdown", this.onOutside)
  }

  // расстояние от первой карточки до её копии
  get loopWidth() {
    const cards = this.trackTarget.children
    return cards[this.count].offsetLeft - cards[0].offsetLeft
  }

  wrap() {
    const loop = this.loopWidth
    if (loop > 0 && this.offset >= loop) {
      this.offset -= loop
      this.element.scrollLeft = this.offset
    }
  }

  tickMobile = (now) => {
    const delta = Math.min(now - this.last, 64)
    this.last = now

    if (!this.paused && !this.holding && now >= this.resumeAt) {
      this.offset += (MOBILE_SPEED * delta) / 1000
      this.wrap()
      this.element.scrollLeft = this.offset
    }

    this.frame = requestAnimationFrame(this.tickMobile)
  }
}
