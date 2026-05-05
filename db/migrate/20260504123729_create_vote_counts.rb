class CreateVoteCounts < ActiveRecord::Migration[8.0]
  def change
    create_table :vote_counts do |t|
      t.string :event_id
      t.integer :upvotes
      t.integer :downvotes

      t.timestamps
    end
  end
end
