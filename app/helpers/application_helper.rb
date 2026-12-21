module ApplicationHelper
  NAV_SECTIONS = {
    "articles" => :articles,
    "brands" => :brands,
    "calibration" => :calibration
  }.freeze

  # Пункт шапки и мобильного меню; активный раздел подчёркивается (см. header.css)
  def nav_link(title, path, section:, klass: "iz-header__link")
    active = current_section == section
    link_to title, path, class: [ klass, ("is-active" if active) ],
                         aria: { current: (active ? "page" : nil) }
  end

  def current_section
    return :outfits if controller_name == "pages" && action_name == "outfits"

    NAV_SECTIONS[controller_name]
  end

  # Русское множественное число: ru_plural(5, "минута", "минуты", "минут")
  def ru_plural(number, one, few, many)
    mod10 = number % 10
    mod100 = number % 100
    word =
      if mod10 == 1 && mod100 != 11 then one
      elsif mod10.between?(2, 4) && !mod100.between?(12, 14) then few
      else many
      end
    "#{number} #{word}"
  end

  # Абзац из базы: [текст](ссылка) → ссылка, перенос строки → <br>
  def format_paragraph(text)
    html = ERB::Util.html_escape(text).to_str
    html = html.gsub(/\[([^\]]+)\]\(([^)\s]+)\)/) do
      label = Regexp.last_match(1)
      url = Regexp.last_match(2)
      external = url.start_with?("http")
      %(<a href="#{url}"#{' target="_blank" rel="noopener"' if external}>#{label}</a>)
    end
    html.gsub("\n", "<br>").html_safe
  end

  # Картинка в рамке с обрезкой или без (см. .iz-frame в application.css)
  def frame_image(url, alt: "", contain: false, klass: nil, loading: "lazy", **options)
    # картинки пока нет — рамка заливается текстурой, как подложка лого
    if url.blank?
      options[:style] = [ "--frame-texture: url('#{image_path("brand/texture.webp")}')", options[:style] ].compact.join("; ")
    end
    tag.div(class: [ "iz-frame", ("iz-frame--contain" if contain), ("iz-frame--empty" if url.blank?), klass ], **options) do
      image_tag(url, alt: alt, loading: loading, decoding: "async") if url.present?
    end
  end
end
