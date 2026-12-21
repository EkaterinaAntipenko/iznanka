json.partial! "api/v1/articles/article", article: @article
json.credits @article.credits
json.sections @article.sections, partial: "api/v1/shared/section", as: :section
