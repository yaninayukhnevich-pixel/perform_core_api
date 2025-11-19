class ReviewStep < ApplicationRecord
  belongs_to :review
  belongs_to :template_step, class_name: "ReviewTemplateStep"

  enum kind: { self_review: 0, manager_review: 1, committee_review: 2 }

  scope :completed, -> { where.not(completed_at: nil) }

  def complete!(actor:)
    Reviews::StepCompletionValidator.new(self, actor).validate!
    transaction do
      update!(completed_at: Time.current)

      Reviews::WorkflowTransitionService.new(review).advance!(self)
    end
  end
end
