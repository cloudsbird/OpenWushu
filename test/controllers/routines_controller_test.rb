require "test_helper"

class RoutinesControllerTest < ActionDispatch::IntegrationTest
  test "library lists routines with Chinese names" do
    get root_path
    assert_response :success
    assert_select ".card__zh", text: "四十二式太极拳"
    assert_select ".card--pending .card__zh", text: /长拳/
    assert_select ".site-footer a[href='https://github.com/cloudsbird/OpenWushu']"
  end

  test "library search" do
    get root_path, params: { q: "lan que wei" }
    assert_select ".result", count: 1
  end

  test "the library switches between groups and remembers the choice" do
    get root_path
    assert_select ".group-switch a[aria-current=page]", text: /B组/
    assert_select ".lib-hero__collection", text: "Junior B · IWUF 1st Compulsory Routines"
    assert_select ".card__zh", text: "四十二式太极拳"

    get library_path(collections(:junior_c))
    assert_response :success
    assert_select ".group-switch a[aria-current=page]", text: /C组/
    assert_select ".lib-hero__collection", text: "Junior C · IWUF Elementary Routines · ages 8–11"
    assert_select ".card__zh", text: "初级长拳"
    assert_select ".card__zh", text: "四十二式太极拳", count: 0

    get root_path
    assert_select ".group-switch a[aria-current=page]", text: /C组/
    assert_select ".card__zh", text: "初级长拳"
  end

  test "the same slug opens each group's own routine" do
    junior_c = collections(:junior_c)
    get routine_path(junior_c, routines(:elementary_changquan))
    assert_response :success
    assert_select "h1", /初级长拳/
    assert_select ".group-badge", "C组 · Junior C"
    assert_select ".breadcrumb a[href=?]", library_path(junior_c)
    assert_select ".move-row__zh", "并步站立"

    # Junior B's 长拳 is still awaiting contributors
    get routine_path(collections(:junior_b), routines(:changquan))
    assert_response :not_found
  end

  test "opening a routine makes its group the one the library opens on" do
    get routine_path(collections(:junior_c), routines(:elementary_changquan))
    get root_path
    assert_select ".group-switch a[aria-current=page]", text: /C组/
  end

  test "links from before the groups lead to Junior B" do
    get "/routines/taiji-42?m=2"
    assert_response :moved_permanently
    assert_redirected_to "/junior-b/taiji-42?m=2"

    get "/routines/taiji-42/movements/2/revisions"
    assert_redirected_to "/junior-b/taiji-42/movements/2/revisions"

    get "/routines?q=lan+que+wei"
    assert_redirected_to "/?q=lan+que+wei"
  end

  test "an unknown group is not found" do
    get "/junior-z"
    assert_response :not_found
    get "/junior-z/changquan"
    assert_response :not_found
  end

  test "search covers every group and labels each result's group" do
    get library_path(collections(:junior_b)), params: { q: "bingbu" }
    assert_select ".result", count: 1
    assert_select ".result[href=?]", routine_path(collections(:junior_c), routines(:elementary_changquan), m: 1)
    assert_select ".result .badge", "C组"
  end

  test "locale switch is remembered and keeps Chinese" do
    get root_path, params: { locale: "id" }
    assert_select "html[lang=id]"
    assert_select ".lib-hero__en", text: "Rangkaian wajib"
    get routine_path(routines(:taiji).collection, routines(:taiji))
    assert_select ".move-row__tr", text: "Sikap Pembuka"
    assert_select ".move-row__zh", text: "起势"
  end

  test "locale switch keeps the query but cannot be pointed at another host or a script" do
    get root_path, params: { q: "lan que wei", host: "evil.example", protocol: "javascript", script_name: "javascript:alert(1)//" }
    assert_response :success
    links = css_select(".lang-switch a").map { it["href"] }
    assert_equal 2, links.size
    links.each do |href|
      # A path on this site; the hostile values stay in the query as plain text
      assert href.start_with?("/?"), href
      assert_not_includes href, "javascript:"
      assert_includes href, "q=lan+que+wei"
    end
  end

  test "learn tab opens the selected movement" do
    get routine_path(routines(:taiji).collection, routines(:taiji), m: 2)
    assert_response :success
    assert_select "[data-routine-player-target=list][hidden]"
    assert_select "article[data-n='2']:not([hidden])"
    assert_select "article[data-n='1'][hidden]"
    assert_select "article[data-n='2'] .pending"
    assert_select "article[data-n='1'][data-controller=figure-viewer]"
    assert_select ".carpet__label", count: 2
  end

  test "movements tab links into learn" do
    get movements_routine_path(routines(:taiji).collection, routines(:taiji))
    assert_select "a.move-row[href=?]", routine_path(routines(:taiji).collection, routines(:taiji), m: 2)
  end

  test "unpublished routines are not found" do
    get routine_path(routines(:changquan).collection, routines(:changquan))
    assert_response :not_found
  end

  test "header shows the signed-in member and an unverified badge" do
    sign_in_as users(:unverified)
    get root_path
    assert_response :success
    assert_select ".account__name", "Budi"
    assert_select ".account a.badge[href=?]", email_verification_path
    assert_select "form[action=?] button", session_path
  end

  test "visitors see sign in and sign up" do
    get routine_path(routines(:taiji).collection, routines(:taiji))
    assert_response :success
    assert_select ".account a[href=?]", new_session_path
    assert_select ".account a[href=?]", new_registration_path
  end
end
