# категории вещей — для фильтров: ключ идёт в ?category=
json.categories Item::CATEGORIES
json.brands @brands, partial: "api/v1/brands/brand", as: :brand
