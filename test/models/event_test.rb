require "test_helper"

class EventTest < ActiveSupport::TestCase
  test "requires title and date and external_id" do
    event = Event.new(title: nil, date: nil, external_id: nil)

    assert_not event.valid?
    assert_includes event.errors[:title], "can't be blank"
    assert_includes event.errors[:date], "can't be blank"
    assert_includes event.errors[:external_id], "can't be blank"
  end

  test "requires unique external_id" do
    duplicate = Event.new(
      title: "Another",
      date: Time.current,
      external_id: events(:one).external_id
    )

    assert_not duplicate.valid?
    assert_includes duplicate.errors[:external_id], "has already been taken"
  end
end
