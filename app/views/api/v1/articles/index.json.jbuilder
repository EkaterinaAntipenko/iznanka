json.partial! "api/v1/shared/pagination"
# темы — для фильтров: ключ идёт в ?topic=
json.topics Article::TOPICS
json.articles @articles, partial: "api/v1/articles/article", as: :article
