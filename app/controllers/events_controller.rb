class EventsController < ApplicationController
  before_action :authenticate_user!

  def index
    @events = Event.order(:date)
    @vote_counts = VoteCount.indexed_by_event_id
  end

  def upvote
    Voting::UpvoteEvent.new(event_id: params[:id], user_id: current_user.id).call
    redirect_to events_path, notice: "Vote recorded."
  end

  def downvote
    Voting::DownvoteEvent.new(event_id: params[:id], user_id: current_user.id).call
    redirect_to events_path, notice: "Vote recorded."
  end

  def sync
    synced_count = BillettoFetcher.new.call
    redirect_to events_path, notice: "Synced #{synced_count} events from Billetto."
  rescue BillettoFetcher::ApiError => e
    Rails.logger.error("Billetto sync failed: #{e.message.truncate(1000)}")
    redirect_to events_path
  end
end