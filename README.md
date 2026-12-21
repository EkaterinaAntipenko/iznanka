# Изнанка

Медиа о малых российских брендах неформальной одежды: сайт на Rails и API только для чтения для мини-аппа ВКонтакте. Мини-апп — отдельный репозиторий [iznanka-miniapp](https://github.com/EkaterinaAntipenko/iznanka-miniapp).

Ruby 4.0.10, Rails 8.1, SQLite, Propshaft, importmap, Turbo, Stimulus, CarrierWave, Jbuilder, rack-cors.

## Как запустить

```
bundle install
bin/rails db:setup
bin/rails s
```

`db:setup` создаёт базу и заполняет её из `db/seeds`: 50 брендов, их вещи и 30 статей. Сайт откроется на http://localhost:3000.

Шрифт Suisse Intl Black коммерческий и в репозиторий не входит: если он установлен, сайт берёт его, иначе — Inter или Arial Black.

## Тесты

```
PARALLEL_WORKERS=1 bin/rails test
```

## API

`/api/v1/articles`, `/api/v1/brands`, `/api/v1/items` — описание в [docs/api-v1.md](docs/api-v1.md). Адреса, с которых мини-апп может читать API, задаёт переменная `MINIAPP_ORIGINS`.

## Фото

Фото брендов и вещей в `db/seeds/images` взяты с Vitrine и принадлежат правообладателям. Перед публичным размещением проверьте условия их использования.
