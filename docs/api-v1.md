# API «Изнанки», версия 1

API только для чтения: отдаёт JSON для мини-аппа ВКонтакте и других клиентов, которым нужны статьи, бренды и вещи «Изнанки». Записать через API ничего нельзя.

Мини-апп ВКонтакте — отдельный репозиторий [iznanka-miniapp](https://github.com/EkaterinaAntipenko/iznanka-miniapp).

Адрес: `/api/v1`, например `http://localhost:3000/api/v1/brands`.

## Запросы

| Метод | Путь | Что отдаёт |
|---|---|---|
| `GET` | `/articles` | Статьи, новые сверху |
| `GET` | `/articles/:slug` | Статья целиком: разделы с текстом и картинками |
| `GET` | `/brands` | Бренды по порядку, как на сайте |
| `GET` | `/brands/:slug` | Бренд: «О бренде», его вещи и статьи о нём |
| `GET` | `/items` | Вещи всех брендов |
| `GET` | `/items/:slug` | Карточка вещи: галерея, «Детали», «Материал», «История» |

### Фильтры

| Запрос | Параметр | Что делает |
|---|---|---|
| `/articles` | `topic=material` | Статьи одной темы: `material`, `brand`, `creation`, `item` |
| `/articles` | `brand=otrada` | Статьи о бренде |
| `/articles` | `featured=true` | Три главные статьи, как вверху раздела «Статьи» |
| `/brands` | `featured=true` | Бренды с главной страницы |
| `/brands` | `category=jewelry` | Бренды, у которых есть вещи этой категории |
| `/items` | `brand=otrada` | Вещи бренда |
| `/items` | `category=jewelry` | Вещи одной категории: `clothing`, `accessories`, `jewelry`, `art`, `other` |
| `/items` | `calibration=true` | Вещи, отобранные для калибровки, в её порядке |

Названия тем и категорий по-русски приходят вместе со списком: `topics` в `/articles`, `categories` в `/brands` и `/items`. Ключ идёт в фильтр, название — на кнопку:

```json
{ "topics": { "material": "О материале", "brand": "О бренде", "creation": "О создании", "item": "О вещи" } }
```

### Страницы

`/articles` и `/items` отдают список по страницам: `page` (с 1) и `per_page` (по умолчанию 20, не больше 100). Неверные числа заменяются значениями по умолчанию. Рядом со списком — сколько всего записей и страниц:

```json
{
  "count": 30,
  "page": 2,
  "per_page": 10,
  "pages": 3,
  "articles": []
}
```

`/brands` отдаёт всех сразу: брендов немного.

## Ответы

### Статья в списке

```json
{
  "id": 1,
  "slug": "monument",
  "title": "Monument",
  "subtitle": "…",
  "topic": "brand",
  "topic_name": "О бренде",
  "published_on": "2026-12-01",
  "reading_time": 4,
  "featured": true,
  "cover_url": "http://localhost:3000/uploads/article/cover/1/cover.webp",
  "url": "http://localhost:3000/articles/monument",
  "brand": { "slug": "monument", "name": "Monument", "logo_url": "…", "url": "…" }
}
```

`brand` — `null`, если статья не о бренде. `reading_time` — минуты. `url` — эта же статья на сайте.

В `/articles/:slug` к этому добавляются `credits` и `sections` — разделы по порядку:

```json
{
  "title": "Начало",
  "show_heading": true,
  "in_toc": true,
  "toc_title": "Начало",
  "paragraphs_html": ["Первый абзац.", "Второй абзац со <a href=\"https://vitrine.market/\" target=\"_blank\" rel=\"noopener\">ссылкой</a>."],
  "image_url": null,
  "caption": null
}
```

`paragraphs_html` — готовый HTML, его можно вставлять как есть: текст уже экранирован, ссылки из базы стали тегами `<a>`, переносы строк — `<br>`. `show_heading: false` — заголовок раздела на сайте не показывается, `in_toc` — есть ли раздел в оглавлении.

### Бренд

В списке: `id`, `slug`, `name`, `category`, `city`, `logo_url`, `cover_url`, `item_categories` (категории его вещей), `items_count`, `url`.

В `/brands/:slug` к этому добавляются `founder`, `aesthetic`, `address`, `website_url`, `telegram_url`, `vitrine_url`, `about_url` (страница «О бренде» на сайте), `sections` (разделы «О бренде», как у статьи), `items` (вещи бренда) и `articles` (статьи о нём).

### Вещь

В списке: `id`, `slug`, `name`, `category`, `category_name`, `photo_url`, `model_photo_url`, `url` (карточка вещи в калибровке на сайте) и `brand` — бренд коротко.

В `/items/:slug` к этому добавляются:

- `gallery` — адреса фото для галереи;
- `details_html` и `story_html` — блоки «Детали» и «История», готовый HTML, как абзацы разделов; `null`, если текста нет;
- `material` — блок «Материал»: `material`, `print`, `pattern` (лекала), `gender`, `color`; пустые поля — `null`, на сайте вместо них пишется «-»;
- `shop_url` — кнопка «На сайт бренда».

### Картинки

Все `*_url` и `gallery` — полные адреса с адресом сервера: мини-апп открыт с другого адреса и сам их не достроит. Если картинки нет — `null`.

### Ошибки

Неизвестный `slug` — в том числе в фильтре `brand` — отвечает статусом `404`:

```json
{ "error": "not_found" }
```

## CORS

Мини-апп открывается с другого адреса, поэтому сервер разрешает ему читать `/api/*` — только `GET`, `HEAD` и `OPTIONS`. Адреса мини-аппа задаются переменной `MINIAPP_ORIGINS` через запятую, точно — со схемой и портом:

```text
MINIAPP_ORIGINS=https://prod-app00000000-0000000000.pages-ac.vk-apps.com,http://localhost:5173
```

Без переменной разрешён только локальный сервер разработки мини-аппа: `http://localhost:5173`, `http://127.0.0.1:5173` и `https://localhost:5173` (так он запускается командой `yarn vk`, чтобы открыть мини-апп внутри ВКонтакте). `*` не используется. Картинкам CORS не нужен: тег `<img>` грузит их с любого адреса.

## Проверка

```sh
bin/rails test test/integration/api_test.rb
```
