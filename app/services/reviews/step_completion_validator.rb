module Reviews
  class StepCompletionValidator
    def initialize(step, actor)
      @step = step
      @actor = actor
    end

    def validate!
      raise StandardError, "Step already completed" if step.completed?
      raise StandardError, "Not allowed to complete this step" unless allowed_actor?
      raise StandardError, "Previous step(s) incomplete" unless previous_steps_completed?
      validate_required_fields!
    end

    private

    attr_reader :step, :actor

    def allowed_actor?
      case step.kind
      when "self_review"
        actor.employee_id == step.review.employee_id
      when "manager_review"
        actor.has_role?(:manager) || actor.id == step.review.initiator_id
      when "committee_review"
        actor.has_role?(:committee_member)
      else
        false
      end
    end

    def previous_steps_completed?
      step.review.review_steps.where("position < ?", step.position).all?(&:completed?)
    end

    def validate_required_fields!
      required_fields = step.metadata.fetch("fields", []).select { |f| f["required"] }.map { |f| f["key"] }
      missing = required_fields.reject { |k| step.metadata&.key?(k) && step.metadata[k].present? }
      raise StandardError, "Missing required fields: #{missing.join(', ')}" if missing.any?
    end
  end
end
