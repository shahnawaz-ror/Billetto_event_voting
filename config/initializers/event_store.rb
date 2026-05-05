Rails.configuration.x.event_store ||= RailsEventStore::Client.new(
  repository: RubyEventStore::ActiveRecord::EventRepository.new
)

unless Rails.configuration.x.event_store_subscriptions_registered
  ApplicationSubscriptions.call(event_store: Rails.configuration.x.event_store)
  Rails.configuration.x.event_store_subscriptions_registered = true
end