module Voting
  class Publisher
    def initialize(event_store:)
      @event_store = event_store
    end

    def call(event:, stream_name:)
      event_store.publish(event, stream_name: stream_name)
      handlers_for(event.class).each { |handler| handler.call(event) }
    end

    private

    attr_reader :event_store

    def handlers_for(event_class)
      Array(Events.subscriptions[event_class])
    end
  end
end
