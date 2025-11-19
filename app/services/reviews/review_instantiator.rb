module Reviews
  class ReviewInstantiator
    def initialize(template:, review:)
      @template = template
      @review = review
    end

    def call
      ActiveRecord::Base.transaction do
        template.template_steps.order(:position).each do |tpl_step|
          review.review_steps.create!(
            position: tpl_step.position,
            kind: tpl_step.kind,
            title: tpl_step.title,
            metadata: tpl_step.metadata,
            template_step_id: tpl_step.id,
            status: :pending
          )
        end
        review.update!(status: :in_progress, started_at: Time.current)
      end
      review
    end

    private

    attr_reader :template, :review
  end
end
