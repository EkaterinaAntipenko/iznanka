class Api::V1::BrandsController < Api::V1::BaseController
  # Бренды по порядку, как на сайте. ?featured=true — бренды с главной,
  # ?category=jewelry — бренды, у которых есть вещи этой категории (фильтр на странице брендов)
  def index
    brands = Brand.includes(:items)
    brands = flag?(:featured) ? brands.featured : brands.ordered
    brands = brands.where(id: Item.where(category: params[:category]).select(:brand_id)) if params[:category].present?

    @brands = brands
  end

  # Бренд: «О бренде» (разделы и контакты), «Одежда бренда» (вещи) и статьи о нём
  def show
    @brand = Brand.includes(:sections, :items).find_by!(slug: params[:slug])
    @articles = @brand.articles.recent
  end
end
