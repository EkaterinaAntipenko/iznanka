class PagesController < ApplicationController
  def home
    @brands = Brand.featured
    @articles = Article.regular.recent.includes(:brand).limit(9)
  end

  def outfits; end
  def about; end
  def suggest; end
  def contacts; end
  def styleguide; end
end
