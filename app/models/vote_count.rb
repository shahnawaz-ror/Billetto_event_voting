class VoteCount < ApplicationRecord
  validates :event_id, presence: true, uniqueness: true
  validates :upvotes, :downvotes, numericality: { greater_than_or_equal_to: 0 }

  def self.indexed_by_event_id
    all.index_by { |record| record.event_id.to_s }
  end
end
