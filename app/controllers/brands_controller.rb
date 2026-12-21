class BrandsController < ApplicationController
  before_action :set_brand, only: %i[show about]

  def index
    @brands = Brand.ordered.includes(:items, :sections)
    # Картинки всех брендов для правых колонок: по две от каждого
    @gallery = @brands.flat_map do |brand|
      topic = brand.item_categories.join(" ")
      brand.gallery_urls.first(2).map { |image| { image: image, name: brand.name, url: brand_path(brand), topic: topic } }
    end
    @gallery.each_with_index { |tile, index| tile[:order] = index }
  end

  # «Одежда бренда»: вещи бренда с фильтрами по категориям
  def show
    @items = @brand.items
  end

  # «О бренде»: разделы с оглавлением, как в статье
  def about
    @sections = @brand.sections
  end

  private

  def set_brand
    @brand = Brand.find_by!(slug: params[:slug])
  end
end
