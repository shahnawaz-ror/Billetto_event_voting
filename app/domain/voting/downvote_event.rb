module Voting
  class DownvoteEvent
    def initialize(event_id:, user_id:)
      @event_id = event_id
      @user_id = user_id
    end

    def call
      fact = Voting::EventDownvoted.new(data: { event_id: event_id.to_s, user_id: user_id.to_s })
      publisher.call(event: fact, stream_name: "Event$#{event_id}")
    end

    private

    attr_reader :event_id, :user_id

    def event_store
      store = Rails.configuration.x.event_store ||= RailsEventStore::Client.new(
        repository: RubyEventStore::ActiveRecord::EventRepository.new
      )
      unless Rails.configuration.x.event_store_subscriptions_registered
        ApplicationSubscriptions.call(event_store: store)
        Rails.configuration.x.event_store_subscriptions_registered = true
      end
      store
    end

    def publisher
      Voting::Publisher.new(event_store: event_store)
    end
  end
end