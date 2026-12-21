# Сколько всего записей и какая это страница списка (Api::V1::BaseController#paginate)
json.count @count
json.page @page
json.per_page @per_page
json.pages (@count.to_f / @per_page).ceil
