module Voting
  def self.subscriptions
    {
      Voting::EventUpvoted => [ VoteCounter.new ],
      Voting::EventDownvoted => [ VoteCounter.new ]
    }
  end
end
