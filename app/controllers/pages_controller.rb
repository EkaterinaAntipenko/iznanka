class PagesController < ApplicationController
  def home
    @brands = Brand.featured
    @articles = Article.regular.recent.includes(:brand).limit(9)
  end

  # Раздел «Аутфиты» пока не готов — вместо него страница 404 (и такой же ответ сервера)
  def outfits
    render status: :not_found
  end

  def about; end
  def suggest; end
  def contacts; end
  def styleguide; end
end
