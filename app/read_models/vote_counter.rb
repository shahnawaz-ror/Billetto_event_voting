class VoteCounter
  def call(event)
    VoteCount.transaction do
      record = VoteCount.lock.find_or_initialize_by(event_id: event.data.fetch(:event_id).to_s)
      record.upvotes ||= 0
      record.downvotes ||= 0

      if event.is_a?(Voting::EventUpvoted)
        record.upvotes += 1
      elsif event.is_a?(Voting::EventDownvoted)
        record.downvotes += 1
      end

      record.save!
    end
  end
end