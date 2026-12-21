import { Controller } from "@hotwired/stimulus"

// Страница «Бренды».
// — Две колонки картинок плавно едут вверх по кругу, при наведении на них стоят.
// — Наведение на название в списке меняет картинки на картинки этого бренда,
//   когда курсор уходит со списка — возвращаются картинки всех брендов.
// — Одна и та же картинка никогда не видна дважды: если для круга картинок мало,
//   колонка едет вниз до последней и обратно, а если все помещаются — стоит.
// На телефоне картинки и названия показываются по очереди (см. view_switch_controller).
const SPEEDS = [22, 30] // px в секунду при ширине экрана 1916, у колонок разные

export default class extends Controller {
  static targets = ["gallery", "track"]

  connect() {
    this.desktop = window.matchMedia("(min-width: 1024px)")
    this.reduceMotion = window.matchMedia("(prefers-reduced-motion: reduce)")
    this.originals = this.trackTargets.map((track) => track.innerHTML)
    this.offsets = this.trackTargets.map(() => 0)
    this.loopHeights = this.trackTargets.map(() => 0) // длина круга, 0 — колонка не едет по кругу
    this.ranges = this.trackTargets.map(() => 0) // насколько колонка выше окна
    this.directions = this.trackTargets.map(() => 1) // 1 — едет вверх, −1 — обратно
    this.paused = false

    if (!this.desktop.matches) return

    this.trackTargets.forEach((track) => this.loop(track))
    if (!this.reduceMotion.matches) {
      this.last = performance.now()
      this.frame = requestAnimationFrame(this.tick)
    }
  }

  disconnect() {
    cancelAnimationFrame(this.frame)
    this.trackTargets.forEach((track, index) => {
      track.innerHTML = this.originals[index]
      track.style.transform = ""
    })
  }

  pause() {
    this.paused = true
  }

  play() {
    this.paused = false
  }

  show({ params: { name, url, images } }) {
    if (!this.desktop.matches || this.current === name) return
    const urls = typeof images === "string" ? JSON.parse(images) : images
    // у бренда нет картинок — показываем картинки всех брендов, а не предыдущего
    if (!urls || urls.length === 0) {
      this.restore()
      return
    }

    // запоминаем, где ехали картинки всех брендов, чтобы вернуться туда же
    if (!this.current) this.savedOffsets = [...this.offsets]
    this.current = name

    // каждая картинка бренда — один раз, по очереди в левую и правую колонку
    this.trackTargets.forEach((track, column) => {
      track.replaceChildren(
        ...urls.filter((_, index) => index % this.trackTargets.length === column).map((image) => this.tile(image, name, url))
      )
      this.loop(track)
    })
  }

  restore() {
    if (!this.current) return
    this.current = null
    this.offsets = this.savedOffsets
    this.trackTargets.forEach((track, index) => {
      track.innerHTML = this.originals[index]
      this.loop(track)
    })
  }

  tile(image, name, url) {
    const link = document.createElement("a")
    link.className = "iz-brand-tile"
    link.href = url

    const frame = document.createElement("div")
    frame.className = "iz-frame iz-brand-tile__photo"
    const img = document.createElement("img")
    img.src = image
    img.alt = ""
    img.decoding = "async"
    frame.appendChild(img)

    const label = document.createElement("span")
    label.className = "iz-brand-tile__name"
    label.textContent = name

    link.append(frame, label)
    return link
  }

  // Решаем, как поедет колонка.
  // Картинок много — дублируем их и едем по кругу: когда первый набор уезжает целиком,
  // начинаем сначала. Набор должен быть выше окна на одну картинку, иначе копия
  // покажется рядом с оригиналом. Картинок меньше — едем без копий до последней и обратно
  loop(track) {
    const index = this.trackTargets.indexOf(track)
    const tiles = Array.from(track.children)
    const column = track.parentElement
    const visible = column.clientHeight - parseFloat(getComputedStyle(column).paddingTop)
    const tallest = Math.max(0, ...tiles.map((tile) => tile.offsetHeight))

    this.loopHeights[index] = 0
    this.ranges[index] = Math.max(0, track.scrollHeight - visible)

    if (tiles.length > 0 && track.scrollHeight >= visible + tallest) {
      tiles.forEach((tile) => {
        const copy = tile.cloneNode(true)
        copy.setAttribute("aria-hidden", "true")
        copy.tabIndex = -1
        track.appendChild(copy)
      })
      // круг — от первой картинки до её копии, вместе с промежутком между наборами
      this.loopHeights[index] = track.children[tiles.length].offsetTop - tiles[0].offsetTop
      this.offsets[index] %= this.loopHeights[index]
    } else {
      this.offsets[index] = 0
      this.directions[index] = 1
    }
    this.place(track, index)
  }

  place(track, index) {
    track.style.transform = `translate3d(0, ${-this.offsets[index]}px, 0)`
  }

  tick = (now) => {
    const delta = Math.min(now - this.last, 64)
    this.last = now

    if (!this.paused) {
      const scale = this.element.clientWidth / 1916
      this.trackTargets.forEach((track, index) => {
        const step = (SPEEDS[index % SPEEDS.length] * scale * delta) / 1000
        const range = this.ranges[index]

        if (this.loopHeights[index]) {
          this.offsets[index] = (this.offsets[index] + step) % this.loopHeights[index]
        } else if (range) {
          // доехали до края — разворачиваемся
          const next = this.offsets[index] + step * this.directions[index]
          if (next >= range || next <= 0) this.directions[index] *= -1
          this.offsets[index] = Math.min(Math.max(next, 0), range)
        } else {
          return
        }
        this.place(track, index)
      })
    }

    this.frame = requestAnimationFrame(this.tick)
  }
}
