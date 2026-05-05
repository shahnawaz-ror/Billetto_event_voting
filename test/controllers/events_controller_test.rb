require "test_helper"

class EventsControllerTest < ActionDispatch::IntegrationTest
  test "guest cannot access index" do
    get events_url
    assert_redirected_to login_url
  end

  test "guest cannot upvote" do
    event = events(:one)

    post upvote_event_url(event)

    assert_redirected_to login_url
  end

  test "signed user can upvote and projection is updated" do
    event = events(:one)

    assert_difference("VoteCount.where(event_id: event.id.to_s).count", 1) do
      post upvote_event_url(event), headers: { "X-User-Id" => "user_123" }
    end

    assert_redirected_to events_url
    vote = VoteCount.find_by(event_id: event.id.to_s)
    assert_equal 1, vote.upvotes
    assert_equal 0, vote.downvotes
  end

  test "guest cannot sync events" do
    post sync_events_url
    assert_redirected_to login_url
  end

end
