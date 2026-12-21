class CalibrationController < ApplicationController
  CARDS = 9 # на экране три ряда по три карточки, как в макете

  # Лента калибровки: сначала вещи, отобранные для калибровки, свободные места — другим вещам.
  # Все вещи с фото — запас: ими заменяются карточки, брошенные в поля «нравится»
  # и «не нравится» (calibration_controller.js). Запоминать выбор для сортировки вкуса — позже.
  def index
    items = Item.includes(:brand).where.not(photo: nil)
    @cards = items.in_calibration.to_a
    @cards += items.where(calibration_position: nil).ordered.limit(CARDS - @cards.size).to_a if @cards.size < CARDS
    @pool = items.ordered
  end

  # Карточка вещи: галерея, «На сайт бренда», раскрывающиеся блоки
  def show
    @item = Item.includes(:brand, :photos).find_by!(slug: params[:slug])
  end
end
