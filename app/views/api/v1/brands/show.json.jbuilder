json.partial! "api/v1/brands/brand", brand: @brand
json.extract! @brand, :founder, :aesthetic, :address, :website_url, :telegram_url, :vitrine_url
json.about_url about_brand_url(@brand, format: nil)
json.sections @brand.sections, partial: "api/v1/shared/section", as: :section
json.items @brand.items, partial: "api/v1/items/item", as: :item
json.articles @articles, partial: "api/v1/articles/article", as: :article
