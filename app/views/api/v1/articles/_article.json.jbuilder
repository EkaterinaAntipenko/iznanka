json.extract! article, :id, :slug, :title, :subtitle, :topic, :topic_name, :published_on, :reading_time
json.featured article.featured_position.present?
json.cover_url absolute_url(article.cover)
json.url article_url(article, format: nil)

if article.brand
  json.brand { json.partial! "api/v1/brands/short", brand: article.brand }
else
  json.brand nil
end
