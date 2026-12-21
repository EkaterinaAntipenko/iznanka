json.partial! "api/v1/items/item", item: @item
json.gallery @item.gallery_urls.map { |url| absolute_url(url) }
# «Детали» и «История» — готовый HTML, как абзацы разделов
json.details_html @item.details.presence && format_paragraph(@item.details)
json.story_html @item.story.presence && format_paragraph(@item.story)
# «Материал»: пустые поля — null, на сайте вместо них пишется «-»
json.material do
  json.extract! @item, :material, :print, :pattern, :gender, :color
end
json.shop_url @item.shop_url
