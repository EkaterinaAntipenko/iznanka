import { Controller } from "@hotwired/stimulus"

// Калибровка: выбор «нравится / не нравится».
// — Зажали карточку (или начали тянуть) — по бокам выезжают тёмные поля:
//   слева разбитое сердечко, справа сердечко. Отпустили — поля уезжают.
// — Мышью карточку тянут в любую сторону; на телефоне смахивают пальцем вбок,
//   а вертикальный скролл остаётся у страницы (touch-action: pan-y в calibration.css).
// — Карточку поднесли к полю (палец или её середина над полем) или резко бросили
//   в его сторону — вещь исчезает в поле, на её место встаёт другая из запаса
//   (<template>): по кругу, в случайном порядке, без тех, что уже на экране.
// — Отпустили мимо полей — карточка возвращается на место. Короткое нажатие открывает вещь.
// — На телефоне карточки — колода, как в Tinder: видна одна, под ней лежат следующие.
//   Смахнули верхнюю дальше трети её ширины — она улетает за край экрана, а новая вещь
//   ложится вниз стопки. Место в стопке — переменная --depth (calibration.css).
// Выбор пока не запоминаем: контроллер только сообщает о нём событием calibration:choose.
const HOLD = 250 // мс — столько держат карточку, чтобы появились поля
const START = 8 // px — с какого сдвига нажатие становится перетаскиванием
const FLING = 0.8 // px/мс — бросок вбок быстрее этого тоже считается выбором
const AWAY = 0.35 // доля ширины карточки: в колоде дальше этого — выбор сделан
const TILT = 10 // градусов наклона, когда карточку сдвинули на всю её ширину

export default class extends Controller {
  static targets = ["card", "zone", "pool"]

  connect() {
    this.queue = []
    this.reduceMotion = window.matchMedia("(prefers-reduced-motion: reduce)")
    // ширина та же, что у колоды в calibration.css
    this.deck = window.matchMedia("(max-width: 767.98px)")
    this.deck.addEventListener("change", this.stack)
    this.stack()
  }

  disconnect() {
    this.stop()
    this.hideZones()
    this.deck.removeEventListener("change", this.stack)
  }

  // Раскладываем колоду: верхняя — с меньшим order. Нажать можно только верхнюю карточку,
  // остальные скрыты и от клавиатуры (inert). На широком экране колоды нет — всё доступно
  stack = () => {
    const cards = this.cardTargets
      .filter((card) => !card.classList.contains("is-leaving"))
      .sort((a, b) => a.style.order - b.style.order)
    cards.forEach((card, depth) => {
      card.style.setProperty("--depth", depth)
      card.inert = this.deck.matches && depth > 0
    })
  }

  // Нажатие запоминаем; поля покажем, если карточку подержат или потянут
  press(event) {
    const card = event.currentTarget
    if (!event.isPrimary || event.button !== 0 || card.classList.contains("is-leaving") || this.drag?.moving) return
    this.stop()

    this.drag = {
      card,
      pointer: event.pointerId,
      touch: event.pointerType !== "mouse",
      startX: event.clientX,
      startY: event.clientY,
      x: 0,
      y: 0,
      vx: 0,
      vy: 0,
      time: event.timeStamp,
      moving: false,
      held: false,
      zone: null
    }
    this.holdTimer = setTimeout(() => {
      if (!this.drag) return
      this.drag.held = true
      this.showZones()
    }, HOLD)

    // за мышью и пальцем следим по всему окну: с карточки они уходят за мгновение
    window.addEventListener("pointermove", this.move)
    window.addEventListener("pointerup", this.release)
    window.addEventListener("pointercancel", this.cancel)
  }

  // Перестаём следить за нажатием; возвращает, что успели запомнить
  stop() {
    clearTimeout(this.holdTimer)
    window.removeEventListener("pointermove", this.move)
    window.removeEventListener("pointerup", this.release)
    window.removeEventListener("pointercancel", this.cancel)
    const drag = this.drag
    this.drag = null
    return drag
  }

  move = (event) => {
    const drag = this.drag
    if (!drag || event.pointerId !== drag.pointer) return

    const dx = event.clientX - drag.startX
    const dy = event.clientY - drag.startY

    if (!drag.moving) {
      if (Math.hypot(dx, dy) < START) return
      // пальцем вверх-вниз — это скролл страницы, а не выбор
      if (drag.touch && Math.abs(dy) > Math.abs(dx)) {
        this.stop()
        this.hideZones()
        return
      }
      drag.moving = true
      // указатель мог уже пропасть (палец убрали за мгновение) — тогда захватывать нечего,
      // за движением всё равно следим по окну
      try {
        drag.card.setPointerCapture(drag.pointer)
      } catch {}
      drag.card.getAnimations().forEach((animation) => animation.cancel())
      drag.card.classList.add("is-dragging")
      this.showZones()
    }

    // на телефоне карточка ездит только вбок
    const x = dx
    const y = drag.touch ? 0 : dy
    const elapsed = event.timeStamp - drag.time
    if (elapsed > 0) {
      drag.vx = (x - drag.x) / elapsed
      drag.vy = (y - drag.y) / elapsed
    }
    Object.assign(drag, { x, y, time: event.timeStamp })
    this.place(drag.card, x, y)
    this.highlight(drag, event)
  }

  release = (event) => {
    if (!this.drag || event.pointerId !== this.drag.pointer) return
    const drag = this.stop()

    // карточку подержали или потянули — «клик» после этого не должен открыть вещь
    if (drag.moving || drag.held) this.draggedAt = event.timeStamp
    if (!drag.moving) {
      this.hideZones()
      return
    }
    drag.card.classList.remove("is-dragging")

    // задержали карточку перед тем, как отпустить, — броска не было
    if (event.timeStamp - drag.time > 100) Object.assign(drag, { vx: 0, vy: 0 })
    const flung = Math.abs(drag.vx) > FLING && Math.abs(drag.vx) > Math.abs(drag.vy)
    const zone = drag.zone || (flung ? this.zoneTargets.find((target) => this.side(target) === Math.sign(drag.vx)) : null)

    if (zone) {
      this.choose(drag, zone)
    } else {
      this.hideZones()
      this.settle(drag)
    }
  }

  cancel = (event) => {
    if (!this.drag || event.pointerId !== this.drag.pointer) return
    const drag = this.stop()
    this.hideZones()
    if (!drag.moving) return

    drag.card.classList.remove("is-dragging")
    this.settle(drag)
  }

  guard(event) {
    if (this.draggedAt && event.timeStamp - this.draggedAt < 500) {
      event.preventDefault()
      event.stopPropagation()
    }
  }

  // ссылку и картинку браузер сам умеет «перетаскивать» — это мешает
  prevent(event) {
    event.preventDefault()
  }

  // долгое нажатие пальцем открывает меню ссылки — пока карточку держат, оно не нужно
  menu(event) {
    if (this.drag) event.preventDefault()
  }

  showZones() {
    this.element.classList.add("is-choosing")
  }

  hideZones() {
    this.element.classList.remove("is-choosing")
    this.zoneTargets.forEach((zone) => zone.classList.remove("is-active"))
  }

  // Подсвечиваем поле, если над ним палец или середина карточки.
  // В колоде поля узкие, поэтому там считаем, насколько карточку сдвинули вбок
  highlight(drag, event) {
    if (this.deck.matches) {
      const away = Math.abs(drag.x) > drag.card.offsetWidth * AWAY
      drag.zone = away ? this.zoneTargets.find((zone) => this.side(zone) === Math.sign(drag.x)) : null
      this.zoneTargets.forEach((zone) => zone.classList.toggle("is-active", zone === drag.zone))
      return
    }

    const box = drag.card.getBoundingClientRect()
    const center = { x: box.left + box.width / 2, y: box.top + box.height / 2 }
    drag.zone =
      this.zoneTargets.find((zone) => {
        const rect = zone.getBoundingClientRect()
        const inside = (point) => point.x >= rect.left && point.x <= rect.right && point.y >= rect.top && point.y <= rect.bottom
        return inside({ x: event.clientX, y: event.clientY }) || inside(center)
      }) || null
    this.zoneTargets.forEach((zone) => zone.classList.toggle("is-active", zone === drag.zone))
  }

  // −1 — поле слева, 1 — справа
  side(zone) {
    return zone.dataset.choice === "like" ? 1 : -1
  }

  place(card, x, y) {
    card.style.translate = `${x}px ${y}px`
    card.style.rotate = `${this.tilt(card, x)}deg`
  }

  tilt(card, x) {
    return Math.max(-TILT, Math.min(TILT, (x / card.offsetWidth) * TILT))
  }

  // Вещь исчезает в поле: карточка уменьшается и тает в его середине, потом поля уезжают.
  // В колоде карточка улетает за край экрана, а следующая сразу поднимается наверх
  choose({ card, x, y }, zone) {
    this.dispatch("choose", { detail: { itemId: card.dataset.itemId, choice: zone.dataset.choice } })
    card.classList.add("is-leaving")
    zone.classList.add("is-active")

    const finish = () => {
      this.replace(card)
      this.hideZones()
    }
    if (this.reduceMotion.matches) {
      finish()
      return
    }

    if (this.deck.matches) {
      // сердечки гаснут, как только отпустили; выбранное остаётся большим, пока гаснет
      this.element.classList.remove("is-choosing")
      this.stack()
      const side = this.side(zone)
      const from = this.tilt(card, x)
      card
        .animate(
          [
            { translate: `${x}px ${y}px`, rotate: `${from}deg` },
            { translate: `${side * (window.innerWidth + card.offsetWidth)}px ${y}px`, rotate: `${side * TILT * 2}deg` }
          ],
          { duration: 350, easing: "cubic-bezier(0.25, 0.6, 0.4, 1)", fill: "forwards" }
        )
        .finished.then(finish)
      return
    }

    // куда лететь: от исходного места карточки до середины поля
    const box = card.getBoundingClientRect()
    const target = zone.getBoundingClientRect()
    const toX = target.left + target.width / 2 - (box.left + box.width / 2 - x)
    const toY = target.top + target.height / 2 - (box.top + box.height / 2 - y)
    const from = this.tilt(card, x)

    card
      .animate(
        [
          { translate: `${x}px ${y}px`, rotate: `${from}deg`, scale: 1.03, opacity: 1 },
          { translate: `${toX}px ${toY}px`, rotate: `${from * 2}deg`, scale: 0.2, opacity: 0 }
        ],
        { duration: 400, easing: "cubic-bezier(0.5, 0, 0.9, 0.5)", fill: "forwards" }
      )
      .finished.then(finish)
  }

  // Отпустили мимо полей — карточка пружинисто возвращается на место
  settle({ card, x, y }) {
    card.style.translate = ""
    card.style.rotate = ""
    if (this.reduceMotion.matches) return

    card.animate(
      [
        { translate: `${x}px ${y}px`, rotate: `${this.tilt(card, x)}deg` },
        { translate: "0px 0px", rotate: "0deg" }
      ],
      { duration: 450, easing: "cubic-bezier(0.34, 1.4, 0.64, 1)" }
    )
  }

  // На место исчезнувшей карточки встаёт новая вещь; в колоде она ложится вниз стопки
  replace(card) {
    const next = this.nextCard()
    if (this.deck.matches) {
      next.style.order = Math.max(...this.cardTargets.map((target) => Number(target.style.order))) + 1
      card.replaceWith(next)
      this.stack()
      return
    }

    next.style.order = card.style.order
    card.replaceWith(next)
    this.stack()
    if (this.reduceMotion.matches) return

    next.animate(
      [
        { opacity: 0, scale: 0.92 },
        { opacity: 1, scale: 1 }
      ],
      { duration: 450, easing: "cubic-bezier(0.22, 0.61, 0.36, 1)" }
    )
  }

  // Следующая вещь из запаса: по кругу в случайном порядке, без тех, что уже на экране
  nextCard() {
    const visible = new Set(this.cardTargets.map((card) => card.dataset.itemId))
    const fresh = (card) => !visible.has(card.dataset.itemId)

    let index = this.queue.findIndex(fresh)
    if (index === -1) {
      // круг закончился — перемешиваем запас заново
      this.queue = shuffle(Array.from(this.poolTarget.content.children))
      index = Math.max(this.queue.findIndex(fresh), 0)
    }
    const [card] = this.queue.splice(index, 1)
    return document.importNode(card, true)
  }
}

function shuffle(list) {
  for (let i = list.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1))
    ;[list[i], list[j]] = [list[j], list[i]]
  }
  return list
}
