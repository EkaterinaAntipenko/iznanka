import { Controller } from "@hotwired/stimulus"

// Фильтры по темам/категориям: мгновенно обновляют карточки, выбрать можно несколько.
// Выбранный пункт пишется с тире (aria-pressed → CSS). Ничего не выбрано — показываем всё.
// Карточки в колонках после фильтрации заново раскладываются слева направо.
export default class extends Controller {
  static targets = ["option", "card", "column", "empty"]

  toggle(event) {
    const option = event.currentTarget
    const pressed = option.getAttribute("aria-pressed") === "true"
    option.setAttribute("aria-pressed", String(!pressed))
    this.apply()
  }

  apply() {
    const selected = this.optionTargets
      .filter((option) => option.getAttribute("aria-pressed") === "true")
      .map((option) => option.dataset.value)

    const matches = (card) => {
      if (selected.length === 0) return true
      const values = (card.dataset.topic || "").split(" ")
      return values.some((value) => selected.includes(value))
    }

    this.cardTargets.forEach((card) => {
      card.hidden = !matches(card)
    })

    this.relayout()

    if (this.hasEmptyTarget) {
      // в ленте статей считаем только карточки колонок, выделенные статьи сверху — не в счёт
      const counted = this.hasColumnTarget
        ? this.cardTargets.filter((card) => card.dataset.index !== undefined)
        : this.cardTargets
      this.emptyTarget.hidden = counted.some((card) => !card.hidden)
    }

    this.dispatch("change")
  }

  relayout() {
    if (!this.hasColumnTarget) return

    const columns = this.columnTargets
    const cards = this.cardTargets
      .filter((card) => card.dataset.index !== undefined)
      .sort((a, b) => Number(a.dataset.index) - Number(b.dataset.index))

    let position = 0
    cards.forEach((card) => {
      if (card.hidden) {
        columns[columns.length - 1].appendChild(card)
      } else {
        columns[position % columns.length].appendChild(card)
        position += 1
      }
    })
  }
}
