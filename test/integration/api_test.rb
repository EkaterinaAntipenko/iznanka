require "test_helper"

class ApiTest < ActionDispatch::IntegrationTest
  setup do
    @otrada = Brand.create!(name: "OTRADA", slug: "otrada", city: "Москва", position: 1, featured_position: 1)
    @detal = Brand.create!(name: "деталь.", slug: "detal", position: 2)

    @ring = @otrada.items.create!(name: "Кольцо", slug: "ring", category: "jewelry", calibration_position: 1,
                                  details: "Серебро\n[Витрина](https://vitrine.market/)", material: "серебро")
    @otrada.items.create!(name: "Худи", slug: "hoodie", position: 1)
    @detal.items.create!(name: "Штаны", slug: "pants")
    # имя файла без самого файла — адрес картинки всё равно строится
    @ring.update_column(:photo, "ring.webp")

    silver = Article.create!(title: "О серебре", slug: "silver", topic: "material", featured_position: 1,
                             published_on: Date.new(2026, 12, 1), brand: @otrada)
    silver.sections.create!(title: "Начало", body: "Первый абзац.\n\nВторой <b>абзац</b>.")
    Article.create!(title: "Старое", slug: "old", topic: "brand", published_on: Date.new(2026, 1, 1))
  end

  test "статьи: новые сверху, с фильтрами и по страницам" do
    get "/api/v1/articles"

    assert_response :success
    body = response.parsed_body
    assert_equal %w[silver old], body["articles"].pluck("slug")
    assert_equal 2, body["count"]
    assert_equal "О материале", body["topics"]["material"]

    get "/api/v1/articles", params: { page: 2, per_page: 1 }
    assert_equal %w[old], response.parsed_body["articles"].pluck("slug")
    assert_equal 2, response.parsed_body["pages"]

    get "/api/v1/articles", params: { per_page: "много" }
    assert_equal 20, response.parsed_body["per_page"]

    get "/api/v1/articles", params: { topic: "brand" }
    assert_equal %w[old], response.parsed_body["articles"].pluck("slug")

    get "/api/v1/articles", params: { brand: "otrada" }
    assert_equal %w[silver], response.parsed_body["articles"].pluck("slug")

    get "/api/v1/articles", params: { featured: "true" }
    assert_equal %w[silver], response.parsed_body["articles"].pluck("slug")
  end

  test "статья целиком: разделы с абзацами, текст экранирован" do
    get "/api/v1/articles/silver"

    body = response.parsed_body
    assert_equal "otrada", body["brand"]["slug"]
    assert_equal "http://www.example.com/articles/silver", body["url"]
    assert_equal [ "Первый абзац.", "Второй &lt;b&gt;абзац&lt;/b&gt;." ], body["sections"].first["paragraphs_html"]

    get "/api/v1/articles/old"
    assert_nil response.parsed_body["brand"]
  end

  test "бренды и бренд с вещами и статьями" do
    get "/api/v1/brands"
    assert_equal %w[otrada detal], response.parsed_body["brands"].pluck("slug")
    assert_equal "Украшения", response.parsed_body["categories"]["jewelry"]

    get "/api/v1/brands", params: { category: "jewelry" }
    assert_equal %w[otrada], response.parsed_body["brands"].pluck("slug")

    get "/api/v1/brands", params: { featured: "1" }
    assert_equal %w[otrada], response.parsed_body["brands"].pluck("slug")

    get "/api/v1/brands/otrada"
    body = response.parsed_body
    assert_equal %w[ring hoodie], body["items"].pluck("slug")
    assert_equal %w[silver], body["articles"].pluck("slug")
    assert_equal 2, body["items_count"]
  end

  test "вещи и карточка вещи с полными адресами картинок" do
    get "/api/v1/items", params: { calibration: "true" }
    assert_equal %w[ring], response.parsed_body["items"].pluck("slug")

    get "/api/v1/items", params: { brand: "detal" }
    assert_equal %w[pants], response.parsed_body["items"].pluck("slug")

    get "/api/v1/items/ring"
    body = response.parsed_body
    assert_equal "http://www.example.com/uploads/item/photo/#{@ring.id}/ring.webp", body["photo_url"]
    assert_equal [ body["photo_url"] ], body["gallery"]
    assert_includes body["details_html"], %(<a href="https://vitrine.market/")
    assert_equal "серебро", body["material"]["material"]
    assert_nil body["material"]["color"]
    assert_nil body["story_html"]
  end

  test "неизвестное не найдено и отвечает JSON" do
    get "/api/v1/brands/nothing"
    assert_response :not_found
    assert_equal({ "error" => "not_found" }, response.parsed_body)

    get "/api/v1/items", params: { brand: "nothing" }
    assert_response :not_found
  end

  test "CORS разрешён мини-аппу и не разрешён чужим" do
    get "/api/v1/brands", headers: { "Origin" => "http://localhost:5173" }
    assert_equal "http://localhost:5173", response.headers["access-control-allow-origin"]

    # тот же мини-апп по https (yarn vk) — так его открывают внутри ВКонтакте
    get "/api/v1/brands", headers: { "Origin" => "https://localhost:5173" }
    assert_equal "https://localhost:5173", response.headers["access-control-allow-origin"]

    get "/api/v1/brands", headers: { "Origin" => "http://evil.example" }
    assert_nil response.headers["access-control-allow-origin"]
  end

  test "записи через API нет" do
    post "/api/v1/brands"
    assert_response :not_found
  end
end
