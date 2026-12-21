# Мини-апп ВКонтакте открывается с другого адреса, поэтому браузеру нужно разрешение (CORS).
# Разрешено только чтение и только /api. Адреса мини-аппа задаются переменной MINIAPP_ORIGINS
# (несколько — через запятую); без неё — локальный сервер разработки мини-аппа.
# https://localhost:5173 — он же, запущенный командой yarn vk, чтобы открыть мини-апп внутри ВКонтакте
Rails.application.config.middleware.insert_before 0, Rack::Cors do
  allow do
    origins ENV.fetch("MINIAPP_ORIGINS", "http://localhost:5173,http://127.0.0.1:5173,https://localhost:5173").split(",").map(&:strip).reject(&:empty?)

    resource "/api/*", headers: :any, methods: %i[get head options]
  end
end
