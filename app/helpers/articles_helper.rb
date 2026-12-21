module ArticlesHelper
  # «18.12» — дата на карточке
  def article_short_date(article)
    article.published_on.strftime("%d.%m")
  end

  # «17 декабря 2026» — дата в шапке статьи
  def article_long_date(article)
    l(article.published_on, format: :long)
  end

  def reading_time_label(article)
    ru_plural(article.reading_time.to_i, "минута", "минуты", "минут") + " чтения"
  end

  # Карточки раскладываются по трём колонкам слева направо, как в макете
  def in_columns(records, count = 3)
    columns = Array.new(count) { [] }
    records.each_with_index { |record, index| columns[index % count] << record }
    columns
  end
end
