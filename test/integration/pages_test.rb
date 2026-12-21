require "test_helper"

class PagesTest < ActionDispatch::IntegrationTest
  test "аутфиты пока отдают страницу 404" do
    get outfits_path

    assert_response :not_found
    assert_select "h1.iz-404__code", "404"
    assert_select "a.iz-404__link[href=?]", root_path
  end
end
