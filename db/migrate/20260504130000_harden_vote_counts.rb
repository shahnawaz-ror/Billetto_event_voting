class HardenVoteCounts < ActiveRecord::Migration[8.0]
  def change
    change_column_default :vote_counts, :upvotes, from: nil, to: 0
    change_column_default :vote_counts, :downvotes, from: nil, to: 0
    change_column_null :vote_counts, :upvotes, false, 0
    change_column_null :vote_counts, :downvotes, false, 0
    add_index :vote_counts, :event_id, unique: true
  end
end
