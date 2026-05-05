class ApplicationSubscriptions
  def self.call(event_store:)
    new(event_store: event_store).call
  end

  def initialize(event_store:)
    @event_store = event_store
  end

  def call
    handlers.each do |event_class, event_handlers|
      Array(event_handlers).each do |handler|
        event_store.subscribe(handler, to: [ event_class ])
      end
    end
  end

  private

  attr_reader :event_store

  def handlers
    Events.subscriptions
  end
end