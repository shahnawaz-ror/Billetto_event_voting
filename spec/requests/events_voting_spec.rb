require "rails_helper"

RSpec.describe "Events voting", type: :request do
  let!(:event) do
    Event.create!(
      title: "Spec Event",
      date: Time.current,
      external_id: "spec_ext_1",
      description: "Spec description"
    )
  end

  it "blocks guest users from voting" do
    post upvote_event_path(event)

    expect(response).to redirect_to(login_path)
    expect(VoteCount.where(event_id: event.id.to_s)).to be_empty
  end

  it "records vote for authenticated users" do
    post upvote_event_path(event), headers: { "X-User-Id" => "user_spec_1" }

    expect(response).to redirect_to(events_path)
    vote_count = VoteCount.find_by(event_id: event.id.to_s)
    expect(vote_count.upvotes).to eq(1)
    expect(vote_count.downvotes).to eq(0)
  end
end
