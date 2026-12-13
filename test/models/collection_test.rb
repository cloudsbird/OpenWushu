require "test_helper"

class CollectionTest < ActiveSupport::TestCase
  test "the slug must match the route constraint so it never shadows another page" do
    collection = collections(:junior_c)
    assert collection.valid?
    %w[admin junior-cc junior junior-1].each do |slug|
      collection.slug = slug
      assert_not collection.valid?, slug
    end
  end

  test "a routine slug is unique within its group only" do
    duplicate = collections(:junior_c).routines.new(routines(:elementary_changquan).attributes.except("id", "collection_id"))
    assert_not duplicate.valid?
    assert duplicate.errors.added?(:slug, :taken, value: "changquan")
    assert routines(:changquan).valid?, "Junior B keeps its own changquan"
  end

  test "the group's Chinese name is always shown" do
    assert_equal "C组", collections(:junior_c).name_zh
  end
end
