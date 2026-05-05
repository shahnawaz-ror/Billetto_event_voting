require "test_helper"

class VoteCountTest < ActiveSupport::TestCase
  test "validates uniqueness of event_id" do
    duplicate = VoteCount.new(event_id: vote_counts(:one).event_id, upvotes: 0, downvotes: 0)

    assert_not duplicate.valid?
    assert_includes duplicate.errors[:event_id], "has already been taken"
  end
end
