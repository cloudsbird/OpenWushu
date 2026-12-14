require "test_helper"

class SeedsTest < ActiveSupport::TestCase
  SEED_FILES = Dir[Rails.root.join("db/seeds/routines/*/*.json")].sort

  def run_seeds
    capture_io { load Rails.root.join("db/seeds.rb") }
  end

  test "every routine file numbers its movements 1..n with both translations" do
    assert_equal 15, SEED_FILES.size
    collections = JSON.parse(File.read(Rails.root.join("db/seeds/collections.json"))).map { it["slug"] }
    assert_equal collections, SEED_FILES.map { File.basename(File.dirname(it)) }.uniq
    SEED_FILES.each do |path|
      movements = JSON.parse(File.read(path))["movements"]
      assert_equal (1..movements.size).to_a, movements.map { |m| m["number"] }, path
      movements.each do |m|
        %w[name_zh name_pinyin name_en name_id].each { |field| assert m[field].present?, "#{path} ##{m["number"]} #{field}" }
        %w[steps key_points].each do |list|
          assert_equal m[list]["en"].size, m[list]["id"].size, "#{path} ##{m["number"]} #{list}"
        end
      end
    end
  end

  test "seeding fills blanks, publishes routines with movements and can run twice" do
    commencing = movements(:commencing)
    run_seeds
    run_seeds

    assert_equal [ "Stand naturally." ], commencing.reload.steps["en"], "text edited in the app is kept"
    assert movements(:grasp_right).reload.described?, "blank movements are filled from the seed"

    changquan = collections(:junior_b).routines.find_by!(slug: "changquan")
    assert changquan.published?
    assert_equal "长", changquan.card_zh
    assert_equal 62, changquan.movements.count
    assert_equal 4, changquan.section_count
    assert_equal 15, Routine.published.count
  end

  test "Junior C gets its own routines under the same slugs, citing its own book" do
    run_seeds

    junior_c = Collection.find_by!(slug: "junior-c")
    assert_equal %w[changquan broadsword straight-sword staff spear], junior_c.routines.map(&:slug)
    changquan = junior_c.routines.find_by!(slug: "changquan")
    assert_equal "初级长拳", changquan.name_zh
    assert_equal 38, changquan.movements.count
    assert_equal 4, changquan.section_count
    assert_equal %w[并步站立 虚步亮掌 并步对拳], changquan.movements.where(section: Movement::OPENING).map(&:name_zh)
    assert changquan.movements.all? { it.reference.start_with?("武术初级教程 上册 (C Junior), Elementary Northern Fist, p. ") }
    assert junior_c.routines.flat_map(&:movements).all?(&:described?), "every Junior C movement has steps"
    assert_equal "长拳", collections(:junior_b).routines.find_by!(slug: "changquan").name_zh
  end
end
