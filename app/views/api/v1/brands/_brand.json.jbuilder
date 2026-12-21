json.extract! brand, :id, :slug, :name, :category, :city
json.logo_url absolute_url(brand.logo)
json.cover_url absolute_url(brand.cover)
json.item_categories brand.item_categories
json.items_count brand.items.size
json.url brand_url(brand, format: nil)
