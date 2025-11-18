module Reviews
  class MultistepReview
    def initialize(employee_id, initiator_id)
      @employee_id = employee_id
      @initiator_id = initiator_id
    end

    def start
      ActiveRecord::Base.transaction do
        create_review
        build_default_steps
        broadcast_event
        enqueue_workflow
        enqueue_notifications
        enqueue_analytics
      end

      review
    end

    private

    def create_review
      @review = Review.create!(employee_id: @employee_id, initiator_id: @initiator_id, status: "initiated")
    end

    def build_default_steps
      template = ReviewTemplate.active_default
      template.steps.each_with_index do |step, index|
        ReviewStep.create!(review: @review, step_number: index + 1, name: step.name, status: "pending")
      end
    end

    def broadcast_event
      EventBus.publish(
        topic: "reviews.created",
        payload: { review_id: @review.id, employee_id: @employee_id }
      )
    end

    def enqueue_workflow
      Integrations::WorkflowPublisher.new.start_review(@review)
    end

    def enqueue_notifications
      Integrations::NotificationsPublisher.new.review_started(@review)
    end

    def enqueue_analytics
      Integrations::AnalyticsPublisher.new.review_created(@review)
    end

    def review
      @review
    end
  end
end
