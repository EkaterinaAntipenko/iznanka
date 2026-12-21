json.extract! item, :id, :slug, :name, :category, :category_name
json.photo_url absolute_url(item.photo)
json.model_photo_url absolute_url(item.model_photo)
json.url calibration_item_url(item, format: nil)
json.brand { json.partial! "api/v1/brands/short", brand: item.brand }
