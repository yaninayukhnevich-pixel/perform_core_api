module Messaging
  class Publisher
    def initialize(topic)
      @topic = topic
      @channel = RabbitmqConnection.channel
    end

    def publish(message)
      exchange.publish(message.to_json, routing_key: @topic)
    end

    private

    def exchange
      @exchange ||= @channel.topic("perform.events", durable: true)
    end
  end
end
