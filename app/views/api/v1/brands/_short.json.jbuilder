# Бренд коротко — подпись у статьи или вещи
json.extract! brand, :slug, :name
json.logo_url absolute_url(brand.logo)
json.url brand_url(brand, format: nil)
