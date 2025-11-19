class Api::V1::Reviews::ReviewsController < Api::V1::BaseController
  before_action :set_review
  before_action :authorize_review
  before_action :lock_review, only: %i[update start finish cancel reopen]

  def show
    render_success serialize(@review)
  end

  def update
    @review.assign_attributes(review_params)
    @review.updated_by_id = current_user.id if @review.respond_to?(:updated_by_id=)
    @review.last_interaction_at = Time.current if @review.respond_to?(:last_interaction_at=)
    @review.save!
    render_success serialize(@review)
  rescue ActiveRecord::RecordInvalid => e
    render_error e.record.errors.full_messages, :unprocessable_entity
  end

  def start
    return render_success serialize(@review) if @review.in_progress?

    @review.status = :in_progress
    @review.started_at ||= Time.current
    @review.save!
    render_success serialize(@review)
  rescue StandardError => e
    render_error e.message, :unprocessable_entity
  end

  def finish
    return render_success serialize(@review) if @review.completed?

    ensure_all_steps_completed
    @review.status = :completed
    @review.completed_at = Time.current
    @review.save!
    render_success serialize(@review)
  rescue StandardError => e
    render_error e.message, :unprocessable_entity
  end

  def cancel
    return render_success serialize(@review) if @review.cancelled?

    @review.status = :cancelled
    @review.cancelled_at = Time.current if @review.respond_to?(:cancelled_at=)
    @review.save!
    render_success serialize(@review)
  rescue StandardError => e
    render_error e.message, :unprocessable_entity
  end

  def reopen
    return render_success serialize(@review) if @review.in_progress?

    @review.status = :in_progress
    @review.reopened_at = Time.current if @review.respond_to?(:reopened_at=)
    @review.save!
    render_success serialize(@review)
  rescue StandardError => e
    render_error e.message, :unprocessable_entity
  end

  private

  def set_review
    @review = Review
                .includes(:review_steps, :creator, :assignees)
                .references(:review_steps)
                .find(params[:id])
  end

  def authorize_review
    authorize @review if respond_to?(:authorize)
  end

  def lock_review
    @review.with_lock {}
  end

  def ensure_all_steps_completed
    return if @review.review_steps.all?(&:completed?)
    raise 'all steps must be completed first'
  end

  def serialize(record)
    Api::V1::Reviews::ReviewSerializer.new(record).as_json
  end

  def review_params
    params.require(:review)
          .permit(
            :status,
            :notes,
            :priority,
            :due_at,
            metadata: {},
            flags: [],
            assignee_ids: []
          )
  end

  def render_success(payload, status = :ok)
    render json: { success: true, data: payload }, status: status
  end

  def render_error(message, status)
    render json: { success: false, error: message }, status: status
  end
end
