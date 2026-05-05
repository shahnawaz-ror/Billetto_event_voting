module Events
  def self.subscriptions
    {}
      .merge(Voting.subscriptions)
  end
end
