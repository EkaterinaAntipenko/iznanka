class ArticlesController < ApplicationController
  def index
    @featured = Article.featured.limit(3)
    @articles = Article.regular.recent.includes(:brand)
  end

  def show
    @article = Article.includes(:sections, :brand).find_by!(slug: params[:slug])
  end
end
