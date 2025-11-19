module Reviews
  class WorkflowTransitionService
    def initialize(review)
      @review = review
    end

    def advance!(completed_step)
      if next_step = find_next_step(completed_step)
        activate_step(next_step)
        emit_event(:step_completed, completed_step)
      else
        finalize_review!
      end
    end

    private

    attr_reader :review

    def find_next_step(step)
      review.review_steps.where("position > ?", step.position).order(:position).first
    end

    def activate_step(step)
      step.update!(status: "active")
      Integrations::NotificationsPublisher.new.step_activated(step)
    end

    def finalize_review!
      review.update!(status: "completed", completed_at: Time.current)
      Reviews::EventEmitter.new.review_completed(review)
    end

    def emit_event(type, step)
      case type
      when :step_completed
        Reviews::EventEmitter.new.step_completed(step)
      end
    end
  end
end
