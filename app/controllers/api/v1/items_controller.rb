class Api::V1::ItemsController < Api::V1::BaseController
  # Вещи всех брендов. ?brand=slug, ?category=jewelry;
  # ?calibration=true — вещи, отобранные для калибровки, в её порядке
  def index
    items = Item.includes(:brand)
    items = flag?(:calibration) ? items.in_calibration : items.ordered
    items = items.where(brand: Brand.find_by!(slug: params[:brand])) if params[:brand].present?
    items = items.where(category: params[:category]) if params[:category].present?

    @items = paginate(items)
  end

  # Карточка вещи из калибровки: галерея, блоки «Детали», «Материал», «История»
  def show
    @item = Item.includes(:brand, :photos).find_by!(slug: params[:slug])
  end
end
