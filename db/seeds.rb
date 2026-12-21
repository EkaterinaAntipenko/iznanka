# Данные сайта.
# — 28 брендов и их вещи — из таблицы Vitrine, 30 статей — из документа редакции (db/seeds/data/*.yml).
# — Из макета Figma пока остаются: ряд брендов на главной, лента калибровки,
#   разделы о Monument elements и полный текст статьи о нём.
#
# Запуск: bin/rails db:seed — перед загрузкой таблицы очищаются.

IMAGES = Rails.root.join("db/seeds/images")
DATA = Rails.root.join("db/seeds/data")

def image(path)
  File.open(IMAGES.join(path))
end

def data(name)
  YAML.load_file(DATA.join("#{name}.yml"))
end

def clean_db
  [ Section, ItemPhoto, Item, Article, Brand ].each(&:destroy_all)
  puts "База очищена"
end

SECTION_FIELDS = %w[title toc_title in_toc show_heading body caption image_contain image_mono].freeze

# Разделы есть у брендов («О бренде») и у статей; у фото раздела путь от db/seeds/images
def create_section(record, attrs, position)
  attrs = attrs.stringify_keys
  record.sections.create!(
    attrs.slice(*SECTION_FIELDS).merge(position: position, image: attrs["image"] && image(attrs["image"]))
  )
end

BRAND_FIELDS = %w[name slug position category city founder aesthetic
                  website_url telegram_url vitrine_url address].freeze
ITEM_FIELDS = %w[name slug category position details material print pattern
                 gender color story shop_url].freeze

# 28 брендов со страниц «Бренды» и «Одежда бренда»: разделы «О бренде» и по две вещи с галереей
def create_vitrine_brands
  data("brands").each do |attrs|
    brand = Brand.create!(attrs.slice(*BRAND_FIELDS).merge(logo: attrs["logo"] && image(attrs["logo"])))
    attrs["sections"].each_with_index { |section, index| create_section(brand, section, index) }

    attrs["items"].each do |item_attrs|
      item = brand.items.create!(
        item_attrs.slice(*ITEM_FIELDS).merge(
          photo: image(item_attrs["photo"]),
          model_photo: item_attrs["model_photo"] && image(item_attrs["model_photo"])
        )
      )
      item_attrs["photos"].each_with_index do |path, index|
        item.photos.create!(image: image(path), position: index)
      end
    end
    puts "Бренд «#{brand.name}»: вещей #{brand.items.count}"
  end
end

# Ряд брендов на главной: номер, название, [пометка] и фото
HOME_BRANDS = [
  { slug: "vosem-lun", category: "одежда и аксессуары", cover: "brands/vosem-lun.webp" },
  { slug: "stremlenie-byt", category: "одежда и аксессуары", cover: "brands/stremlenie-byt.webp" },
  { name: "D. F. I", slug: "dfi", category: "одежда", cover: "brands/dfi-card.webp" },
  { name: "GODDAUGHTER", slug: "goddaughter", category: "одежда и аксессуары", cover: "brands/goddaughter.webp" },
  { slug: "the-damb", category: "одежда", cover: "brands/the-damb.webp" },
  { name: "USMANOVFCK", slug: "usmanovfck", category: "одежда", cover: "brands/usmanovfck.webp" }
].freeze

def create_home_brands
  HOME_BRANDS.each_with_index do |attrs, index|
    brand = Brand.find_or_initialize_by(slug: attrs[:slug])
    brand.name ||= attrs[:name]
    brand.position = 100 + index if brand.new_record?
    brand.update!(category: attrs[:category], featured_position: index, cover: image(attrs[:cover]))
    puts "На главной: «#{brand.name}»"
  end
end

# Бренды из статей, которых нет среди 28: их название подписано на карточке статьи.
# Данных о них пока нет — только ссылка на Vitrine, если она есть в источниках статьи.
ARTICLE_BRANDS = [
  { name: "JVCR", slug: "jvcr", vitrine_url: "https://vitrine.market/brand/JVCR" },
  { name: "DDAPE", slug: "ddape", vitrine_url: "https://vitrine.market/brand/DDAPE" },
  { name: "Faro Moscow", slug: "faro-moscow" },
  { name: "виктим", slug: "viktim", vitrine_url: "https://vitrine.market/brand/виктим" },
  { name: "NORTON WELL", slug: "norton-well", vitrine_url: "https://vitrine.market/brand/NORTON%2BWELL" },
  { name: "Out.dump", slug: "out-dump", vitrine_url: "https://vitrine.market/brand/Out.dump" },
  { name: "UNVISION", slug: "unvision" },
  { name: "essay studio", slug: "essay-studio" },
  { name: "monster red", slug: "monster-red" },
  { name: "HYPSOLINE JEWELRY", slug: "hypsoline-jewelry" },
  { name: "EUROPA OFFICIAL", slug: "europa-official" },
  { name: "PLAYS.CLO", slug: "plays-clo" }
].freeze

def create_article_brands
  ARTICLE_BRANDS.each_with_index do |attrs, index|
    Brand.create!(attrs.merge(position: 110 + index))
  end
end

MONUMENT_SECTIONS = [
  {
    title: "О бренде",
    in_toc: false,
    image: "articles/bag-nasledie.webp",
    caption: "Сумка Монумент «НАСЛЕДИЕ»",
    body: "Monument Elements — независимая российская марка одежды и аксессуаров из Кирова, основанная дизайнером Матвеем Барановым. В основе её визуального языка — архивная мода, культура секонд-хендов, панк и рок разных десятилетий. Вещи бренда напоминают находки из чужого гардероба: немного грубые, неоднородные, словно уже имеющие собственную историю. Военная эстетика становится одним из способов выражения авторских идей."
  },
  {
    title: "История",
    body: "Матвей Баранов занимается созданием одежды уже более семи лет. Марка развивается в Кирове, где формируется локальное сообщество вокруг бренда. Помимо выпуска коллекций, команда организует мероприятия, сотрудничает с городскими проектами и проводит открытые воркшопы, на которых посетители могут самостоятельно выбрать и нанести принт на одежду."
  },
  {
    title: "Философия",
    image: "articles/bomber.webp",
    caption: "bomber me «enemy season» black",
    body: "Один из ключевых принципов Monument Elements — «идеальная незавершённость». Следы износа, неоднородность принтов и визуальная грубость становятся частью художественного замысла. Интерес к винтажу здесь можно рассматривать как стремление переосмыслить вещи с прошлым и перенести их характер в современную одежду. Эстетика марки строится на сочетании повседневных предметов гардероба с отсылками к музыкальным субкультурам и военной форме."
  },
  {
    title: "Крой и материалы",
    body: "Особое внимание в Monument Elements уделяют выбору тканей, фактуре поверхности и способам нанесения изображений. Специальные техники печати позволяют добиться эффекта состаренной графики. Среди изделий марки — футболки, худи, бомберы и кожаные аксессуары. Показательным примером стала сумка «Наследие», выполненная из натуральной кожи с камуфляжной подкладкой. При индивидуальном заказе покупатель может выбрать цвет, фактуру кожи и отдельные детали изделия."
  },
  {
    title: "Производство и цена",
    toc_title: "Производство",
    body: "По информации марки, изделия производятся вручную в Кирове. Некоторые модели доступны по предзаказу или изготавливаются с учётом индивидуальных пожеланий покупателя. Бомбер Enemy Season представлен по цене 13 999 рублей, кожаная сумка «Наследие» — 29 900 рублей. Заявленный срок изготовления сумки составляет от 10 до 20 дней. На стоимость таких изделий могут влиять выбор материалов, сложность конструкции и возможность персонализации. Подробную структуру себестоимости бренд публично не раскрывает."
  },
  {
    title: "Где найти",
    image: "articles/map.webp",
    caption: "Адрес концепт-стора",
    image_mono: true,
    # [текст](ссылка) превращается в ссылку, перенос строки — в <br>.
    # Настоящие адреса сайта и Telegram придут вместе с данными.
    body: "[Официальный сайт](#)\n[Telegram](#)\n[Витрина](https://vitrine.market/)\n\nКиров, ул. Ленина, 95А — concept store"
  }
].freeze

def create_monument
  brand = Brand.create!(
    name: "Monument elements",
    slug: "monument-elements",
    category: "одежда и аксессуары",
    city: "Киров, Россия",
    founder: "Матвей Баранов",
    aesthetic: "Деконструкция",
    address: "Киров, ул. Ленина, 95А — concept store",
    position: 120
  )
  MONUMENT_SECTIONS.each_with_index { |attrs, index| create_section(brand, attrs, index) }
  brand.items.create!(name: "Сумка «Наследие»", slug: "sumka-nasledie", category: "accessories", position: 1,
                      photo: image("articles/bag-card.webp"), model_photo: image("articles/bag-inside.webp"))
  brand.items.create!(name: "Бомбер Enemy Season", slug: "bomber-enemy-season", category: "clothing", position: 2,
                      photo: image("articles/bomber.webp"))
  puts "Бренд «Monument elements» с разделами"
end

# Лента калибровки: вещи и логотипы брендов из макета.
# position — порядок в ленте: карточки раскладываются по трём колонкам слева направо,
# поэтому колонки выходят как в макете (шапка, пиджак, пуховик | джинсы, лонгслив, наручники | худи…)
CALIBRATION = [
  { brand: "wingsov", slug: "wingsov", logo: "logo-wingsov", item: "DOUBLE ZIP BEANIE", item_slug: "double-zip-beanie",
    photo: "beanie", category: "accessories", position: 1 },
  { brand: "MIKHAIL SAKHNO Y CORDOSAR", slug: "mikhail-sakhno-y-cordosar", logo: "logo-sakhno", item: "Taldom misdemeanor",
    item_slug: "taldom-misdemeanor", photo: "taldom", category: "clothing", position: 2 },
  { brand: "Échelon", slug: "echelon", logo: "logo-echelon", item: "\"I'll Do\" hoodie fw26",
    item_slug: "ill-do-hoodie-fw26", photo: "ill-do-hoodie", category: "clothing", position: 3 },
  { brand: "OTRADA", slug: "otrada", item: "Пиджак 33", item_slug: "pidzhak-33",
    photo: "ties-jacket", category: "clothing", position: 4 },
  { brand: "sacramental263", slug: "sacramental263", logo: "logo-sacramental", item: "Лонгслив STRIPED В Полоску",
    item_slug: "longsleeve-striped", photo: "striped", category: "clothing", position: 5 },
  { brand: "OPEN SYMBOLS", slug: "open-symbols", logo: "logo-open-symbols", item: "PUFFER JACKET gen 2 milky",
    item_slug: "puffer-jacket-gen-2-milky", photo: "puffer", category: "clothing", position: 7 },
  { brand: "corpse farm", slug: "corpse-farm", logo: "logo-corpse-farm", item: "handcuff bracelet",
    item_slug: "handcuff-bracelet", photo: "handcuff", category: "jewelry", position: 8 }
].freeze

def create_calibration
  CALIBRATION.each_with_index do |attrs, index|
    brand = Brand.find_by(slug: attrs[:slug]) ||
            Brand.create!(name: attrs[:brand], slug: attrs[:slug], position: 130 + index,
                          logo: image("calibration/#{attrs[:logo]}.webp"))
    # «Пиджак 33» уже пришёл из таблицы Vitrine — ставим в ленту его, с настоящими фото
    item = brand.items.find_by(slug: attrs[:item_slug])
    next item.update!(calibration_position: attrs[:position]) if item

    brand.items.create!(
      name: attrs[:item],
      slug: attrs[:item_slug],
      category: attrs[:category],
      position: brand.items.count + 1,
      calibration_position: attrs[:position],
      # фото заранее вписаны в пропорции карточки 427×312
      photo: image("calibration/card/#{attrs[:photo]}.webp")
    )
  end
  puts "Калибровка: #{Item.where.not(calibration_position: nil).count} вещей"
end

# Карточка вещи (второй экран калибровки): галерея, «На сайт бренда», раскрывающиеся блоки
def create_shadowlace
  item = Brand.find_by!(slug: "otrada").items.create!(
    name: "Жакет SHADOWLACE",
    slug: "zhaket-shadowlace",
    category: "clothing",
    position: 3,
    calibration_position: 6,
    details: "Представляем объект кожаный жакет - болеро SHADOWLACE из новой последовательности 0.007.q.\nЖёсткий, архитектурный воротник контрастирует с объёмными дроп-рукавами",
    material: "Эко-кожа",
    gender: "Для девушек",
    color: "Черный",
    story: "Тактильные ощущения и смелые формы выходят на первый план. Бренд, исследующий границы, формы и текстуры - Женская мода, игра с объемами и символами открывает пространство и для мужских интерпретации. Для тех, кто не боится привлекать внимание через фактуру и форму",
    shop_url: "https://vitrine.market/",
    photo: image("item/photo-1.webp"),
    model_photo: image("item/photo-2.webp")
  )
  4.times do |index|
    item.photos.create!(image: image("item/photo-#{index + 1}.webp"), position: index)
  end
  puts "Вещь «#{item.name}» с галереей"
end

MONUMENT_ARTICLE_SECTIONS = [
  {
    title: "введение",
    show_heading: false,
    image: "articles/bag-nasledie.webp",
    caption: "Сумка Монумент «НАСЛЕДИЕ»",
    body: <<~TEXT
      В рассказе Матвея Баранова о кировском Monument elements смешались несколько десятилетий панка и рока, военная одежда и секонд-хенды. Из всего этого списка самый полезный ключ к марке, кажется, даёт последний пункт.

      В секонде у вещей странное соседство. Форменная куртка висит рядом с нарядной сорочкой. На дорогом пальто кто-то заменил пуговицы первыми попавшимися. Первоначальный замысел дизайнера сохранился местами, и часто именно эти места хочется рассмотреть поближе.

      Порой достаточно вывернуть такую вещь наизнанку, чтобы обнаружить целую биографию. Аккуратно зашитую дырку, следы от споротой нашивки, чужие инициалы на воротнике. Можно долго гадать, кому принадлежала эта куртка, почему у неё укорочены рукава и куда делся второй нагрудный карман.

      У новой одежды с этим сложнее. Её история обычно начинается с нас.
    TEXT
  },
  {
    title: "Вещи с прошлым",
    body: <<~TEXT
      Матвей Баранов занимается созданием одежды больше семи лет. Его бренд вырос в Кирове, а среди главных источников вдохновения дизайнер называет винтаж, архивную моду, эстетику секонд-хендов и музыкальные субкультуры разных десятилетий.

      В этом перечне особенно интересно отношение к чужому прошлому. Винтажная одежда позволяет рассматривать дизайнерские решения спустя годы после того, как они появились. Уже понятно, какие материалы красиво состарились, какая фурнитура пережила десятки сезонов, а какие детали оказались совершенно бесполезными. Условная куртка из девяностых к сегодняшнему дню успела пройти довольно суровую проверку. Её стирали, носили под дождём, забывали на даче, передавали младшим братьям и, возможно, несколько раз пытались выбросить. Если спустя тридцать лет она всё ещё вызывает желание забрать её домой, дизайнеру определённо есть что изучить.

      Особенно любопытно наблюдать за тем, как стареют вещи, изначально созданные для конкретной задачи. Рабочие брюки, армейские рубашки, форменные пальто. На них со временем появляется своеобразная карта движений владельца. Ткань светлеет на коленях, края карманов истончаются, на локтях проступают складки. Получается рисунок, который человек создавал годами, совершенно об этом не задумываясь.
    TEXT
  },
  {
    title: "Идеальная незавершённость",
    body: <<~TEXT
      Баранов называет своей целью «идеальную незавершённость». Вещи делают вручную на Вятке, а нужного эффекта на ткани добиваются в том числе разными способами печати.

      В самой формулировке есть небольшое противоречие. Чтобы вещь выглядела незаконченной ровно настолько, насколько задумал автор, приходится довольно хорошо понимать, в какой момент остановиться. Слишком аккуратная потёртость выдаёт свою искусственность. Слишком симметричные разрывы начинают напоминать орнамент. Даже торчащая нитка в определённом месте способна выглядеть подозрительно предусмотрительной.

      Попробуйте специально испачкать белую футболку краской так, чтобы результат выглядел случайным. Скорее всего, уже на третьем пятне вы поймаете себя на том, что выстраиваете композицию.

      В работе с одеждой к этому добавляется ещё одна сложность. Вещи предстоит существовать за пределами фотографии. Рукава будут регулярно закатывать, карманы набивать мелочью, а ткань отправлять в стиральную машину. Художественная задумка должна пережить хотя бы несколько подобных приключений.

      Как именно устроена печать у Monument elements, автор оставляет за кадром. Зато само стремление сохранить ощущение незавершённости многое объясняет в его отношении к одежде. У владельца остаётся возможность продолжить начатое дизайнером.
    TEXT
  },
  {
    title: "Что осталось от панка",
    body: <<~TEXT
      Когда речь заходит о влиянии панк-культуры на моду, первыми вспоминаются английские булавки, кожаные куртки, грубые ботинки и футболки с названиями групп. Хотя, пожалуй, самое ценное наследство панка можно найти в обычной коробке со швейными принадлежностями.

      Отрезать рукава у надоевшей футболки, написать что-нибудь маркером на спине куртки, пришить кусок другой ткани поверх дыры. Для таких экспериментов достаточно иметь под рукой ножницы и некоторую степень недовольства собственным гардеробом.

      В этом подходе есть удивительная свобода обращения с одеждой. Любую купленную вещь можно переделать, испортить, собрать заново и присвоить окончательно.

      Сегодня подобные следы вмешательства давно стали частью дизайнерской моды. За состаренную футболку порой приходится платить значительно больше, чем за её совершенно новую и гладкую родственницу.

      Возникает закономерный вопрос. Что делать с дорогой дизайнерской вещью, когда она действительно начинает изнашиваться?

      В случае Monument elements хочется предположить, что первая настоящая потёртость вполне способна вписаться в первоначальный замысел автора. А у случайно появившегося пятна есть шанс остаться.
    TEXT
  },
  {
    title: "Камуфляж внутри",
    image: "articles/bag-inside.webp",
    image_contain: true,
    caption: "Сумка Монумент «НАСЛЕДИЕ»",
    body: <<~TEXT
      Военная эстетика занимает отдельное место в визуальном языке Monument elements. И особенно интересно рассматривать её на примере вещи, которая большую часть времени может вообще никак её не выдавать.

      Кожаная сумка «Наследие» стоит 29 900 рублей. Её размеры — 43 × 40 × 15 сантиметров. При заказе можно выбрать цвет и фактуру кожи, обсудить отдельные детали. На изготовление бренд отводит от десяти до двадцати дней.

      Снаружи у неё натуральная кожа. Внутри начинается камуфляж. Для военного рисунка это довольно ироничное положение. Когда-то придуманный для маскировки, здесь он сам оказывается спрятан от посторонних глаз. Увидеть его сможет человек, который каждое утро складывает в сумку свои вещи. Или тот, кому попросят достать оттуда ключи.

      Вообще, подкладка — одна из самых недооценённых частей гардероба. Мы можем годами помнить цвет внутренней стороны любимого пальто, хотя никто из окружающих ни разу её не видел. Именно там дизайнер способен позволить себе маленькую вольность, которую владелец будет обнаруживать ежедневно.

      Рядом с камуфляжем у «Наследия» находится удивительно точная примета времени — карман для четырнадцатидюймового MacBook. Именно этот карман спасает сумку от роли реквизита для съёмки про прошлое. Собираешься утром, открываешь её и точно знаешь, в каком десятилетии живёшь.
    TEXT
  },
  {
    title: "Когда вещь становится своей",
    body: <<~TEXT
      У новой кожаной сумки есть короткий период, когда к ней относятся с особенной осторожностью. Её стараются не ставить на пол, проверяют, плотно ли закрыта бутылка с водой, переживают из-за каждой царапины. Потом однажды приходится бежать под дождём. Следом на коже появляется первая заметная отметина. Через несколько месяцев ручки немного темнеют, внутри обнаруживается забытый билет, а у дна поселяется мелочь, которую уже никто не пытается достать. К этому моменту сумку обычно начинают любить гораздо сильнее.

      Возможно, именно здесь и встречаются все увлечения Матвея Баранова. Любовь к винтажу, панковская привычка вмешиваться в готовую вещь, функциональность военной одежды и странное очарование чужого гардероба.

      Однажды созданная на Вятке вещь тоже может оказаться в секонд-хенде. С потёртыми углами, заменённой фурнитурой и следами ремонта, о котором дизайнер никогда не узнает. И кто-нибудь обязательно захочет рассмотреть её поближе.
    TEXT
  }
].freeze

ARTICLE_FIELDS = %w[title slug subtitle topic published_on featured_position].freeze

# У статьи о Monument elements в макете полная версия с фото и оглавлением — в документе тот же текст короче
FULL_TEXT = { "matvey-baranov-i-pravo-na-nerovnyy-kray" => MONUMENT_ARTICLE_SECTIONS }.freeze

# Текст статьи — одним разделом без заголовка, в конце — источники ссылками
def article_sections(attrs)
  text = FULL_TEXT.fetch(attrs["slug"]) { [ { title: "введение", show_heading: false, body: attrs["body"] } ] }
  return text if attrs["sources"].blank?

  sources = attrs["sources"].map { |source| "[#{source["title"]}](#{source["url"]})" }.join("\n")
  text + [ { title: "Источники", body: sources } ]
end

def create_articles
  data("articles").each do |attrs|
    article = Article.create!(
      attrs.slice(*ARTICLE_FIELDS).merge(
        brand: attrs["brand"] && Brand.find_by!(slug: attrs["brand"]),
        cover: attrs["cover"] && image(attrs["cover"]),
        credits: "Текст: редакция «Изнанки»"
      )
    )
    # время чтения статья считает сама по тексту разделов (см. Section)
    article_sections(attrs).each_with_index { |section, index| create_section(article, section, index) }
    puts "Статья «#{article.title}»: #{article.reload.reading_time} мин"
  end
end

def seed
  clean_db
  create_vitrine_brands
  create_home_brands
  create_article_brands
  create_monument
  create_calibration
  create_shadowlace
  create_articles
  puts "Готово: брендов #{Brand.count}, вещей #{Item.count}, статей #{Article.count}"
end

seed
