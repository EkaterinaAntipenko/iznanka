json.partial! "api/v1/shared/pagination"
# категории вещей — для фильтров: ключ идёт в ?category=
json.categories Item::CATEGORIES
json.items @items, partial: "api/v1/items/item", as: :item
