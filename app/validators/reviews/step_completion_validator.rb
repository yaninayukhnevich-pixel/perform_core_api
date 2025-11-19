module Reviews
  class StepCompletionValidator
    ValidationError = Class.new(StandardError)
    ForbiddenError  = Class.new(ValidationError)
    StateError      = Class.new(ValidationError)

    def initialize(step, actor, context: {})
      @step    = step
      @actor   = actor
      @context = context
      @errors  = []
    end

    def validate!
      collect_errors
      raise ValidationError, errors.join(', ') if errors.any?
      true
    end

    private

    def collect_errors
      errors << 'step already completed'         if step.completed?
      errors << 'forbidden actor'                unless allowed_actor?
      errors << 'previous step incomplete'       unless previous_steps_completed?
      errors << 'step locked'                    if locked?
      errors << 'deadline passed'                if deadline_exceeded?
      errors << 'review cancelled'               if review_cancelled?
      errors << 'actor suspended'                if actor_suspended?
      errors << 'actor not assigned'             unless actor_assigned?
      errors << 'insufficient permissions'       unless role_permissions_valid?
      errors << 'redundant step'                 unless step_relevant?
      errors << 'workflow mismatch'              unless workflow_valid?
      errors << 'context invalid'                unless context_valid?
    end

    def allowed_actor?
      case step.kind.to_s
      when 'self_review'
        actor.employee_id == step.review.employee_id
      when 'manager_review'
        actor.has_role?(:manager) || actor.has_role?(:lead)
      when 'committee_review'
        actor.has_role?(:committee) || actor.committee_ids.include?(step.review.committee_id)
      when 'final_summary'
        actor.admin?
      else
        false
      end
    end

    def previous_steps_completed?
      @previous_steps ||= step.review.steps
        .where('position < ?', step.position)
        .to_a

      @previous_steps.all?(&:completed?)
    end

    def locked?
      step.respond_to?(:locked?) && step.locked?
    end

    def deadline_exceeded?
      step.respond_to?(:due_at) &&
        step.due_at &&
        Time.current > step.due_at &&
        !actor.admin?
    end

    def review_cancelled?
      step.review.respond_to?(:cancelled?) && step.review.cancelled?
    end

    def actor_suspended?
      actor.respond_to?(:suspended?) && actor.suspended?
    end

    def actor_assigned?
      return true unless step.respond_to?(:assignee_ids)
      return true if step.assignee_ids.blank?
      step.assignee_ids.include?(actor.id) || actor.admin?
    end

    def role_permissions_valid?
      return true unless step.respond_to?(:required_roles)
      required = Array(step.required_roles).map(&:to_sym)
      return true if required.empty?
      (actor.roles.map(&:to_sym) & required).any? || actor.admin?
    end

    def step_relevant?
      return true unless step.respond_to?(:relevant?)
      step.relevant?
    end

    def workflow_valid?
      return true unless step.review.respond_to?(:workflow_state)
      allowed = %w[in_progress reviewing]
      allowed.include?(step.review.workflow_state.to_s)
    end

    def context_valid?
      return true unless context.is_a?(Hash)
      return false if context[:override] && !actor.admin?
      true
    end

    attr_reader :step, :actor, :context, :errors
  end
end
