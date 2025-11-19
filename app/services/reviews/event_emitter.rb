module Reviews
  class EventEmitter
    def step_completed(step)
      payload = {
        event: "review.step_completed",
        review_id: step.review.id,
        step_id: step.id,
        timestamp: Time.current
      }

      Integrations::RabbitEventPublisher.publish("reviews", payload)
    end

    def review_completed(review)
      payload = {
        event: "review.completed",
        review_id: review.id,
        employee_id: review.employee_id,
        timestamp: Time.current
      }

      Integrations::RabbitEventPublisher.publish("reviews", payload)
    end
  end
end
