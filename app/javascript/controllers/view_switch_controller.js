import { Controller } from "@hotwired/stimulus"

// Переключатель вида на телефоне (страница «Бренды»): столбик названий или столбик картинок.
// Вид хранится в data-view у блока, что показывать — решает CSS.
export default class extends Controller {
  static targets = ["option"]

  select({ currentTarget, params: { view } }) {
    this.element.dataset.view = view
    this.optionTargets.forEach((option) => option.setAttribute("aria-pressed", String(option === currentTarget)))
  }
}
