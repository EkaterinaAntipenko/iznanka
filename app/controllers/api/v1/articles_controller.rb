class Api::V1::ArticlesController < Api::V1::BaseController
  # Статьи, новые сверху. ?topic=material — по теме, ?brand=slug — о бренде,
  # ?featured=true — три главные статьи, как вверху раздела «Статьи» на сайте
  def index
    articles = Article.includes(:brand)
    articles = flag?(:featured) ? articles.featured : articles.recent
    articles = articles.where(topic: params[:topic]) if params[:topic].present?
    articles = articles.where(brand: Brand.find_by!(slug: params[:brand])) if params[:brand].present?

    @articles = paginate(articles)
  end

  # Статья целиком: разделы с текстом и картинками
  def show
    @article = Article.includes(:brand, :sections).find_by!(slug: params[:slug])
  end
end
