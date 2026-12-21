# Раздел статьи или «О бренде». Абзацы — готовый HTML: текст экранирован,
# [текст](адрес) стал ссылкой, перенос строки — <br> (format_paragraph)
json.extract! section, :title, :show_heading, :in_toc, :caption
json.toc_title section.toc_label
json.paragraphs_html section.paragraphs.map { |paragraph| format_paragraph(paragraph) }
json.image_url absolute_url(section.image)
