# Общее для API: только чтение, без сессий, CSRF и шаблонов страниц
class Api::V1::BaseController < ActionController::API
  PER_PAGE = 20
  MAX_PER_PAGE = 100

  # format_paragraph — абзацы из базы со ссылками, как на сайте
  helper ApplicationHelper
  helper_method :absolute_url

  rescue_from ActiveRecord::RecordNotFound do
    render json: { error: "not_found" }, status: :not_found
  end

  private

  # Страница списка: ?page=2&per_page=10. Неверные числа — значения по умолчанию,
  # больше MAX_PER_PAGE за раз не отдаём. Всего записей — @count (api/v1/shared/_pagination)
  def paginate(scope)
    @page = positive_param(:page, 1)
    @per_page = [ positive_param(:per_page, PER_PAGE), MAX_PER_PAGE ].min
    @count = scope.count
    scope.offset((@page - 1) * @per_page).limit(@per_page)
  end

  def positive_param(name, default)
    value = params[name].to_i
    value.positive? ? value : default
  end

  # ?featured=true, ?calibration=1 и т. п.
  def flag?(name)
    ActiveModel::Type::Boolean.new.cast(params[name]) || false
  end

  # Мини-апп открыт с другого адреса, поэтому картинкам нужен полный адрес сервера
  def absolute_url(upload)
    url = upload.respond_to?(:url) ? upload.url : upload
    URI.join("#{request.base_url}/", url).to_s if url.present?
  end
end
