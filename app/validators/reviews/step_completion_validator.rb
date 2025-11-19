module Reviews
  class StepCompletionValidator
    def initialize(step, actor)
      @step = step
      @actor = actor
    end

    def validate!
      raise "Step already completed" if step.completed?
      raise "Forbidden" unless allowed_actor?
      raise "Previous step incomplete" unless previous_steps_completed?
    end

    private

    def allowed_actor?
      case step.kind
      when "self_review"
        actor.employee_id == step.review.employee_id
      when "manager_review"
        actor.has_role?(:manager)
      else
        false
      end
    end

    def previous_steps_completed?
      step.review.steps.where("position < ?", step.position).all?(&:completed?)
    end

    attr_reader :step, :actor
  end
end
