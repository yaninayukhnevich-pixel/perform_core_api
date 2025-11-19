class Api::V1::Reviews::StepsController < Api::V1::BaseController
  before_action :set_step
  before_action :authorize_step
  before_action :validate_state_transition, only: %i[complete update]

  def show
    render json: serialize(@step)
  end

  def update
    @step.assign_attributes(step_params)
    @step.updated_by = current_user if @step.respond_to?(:updated_by=)
    @step.save!
    render json: serialize(@step)
  rescue ActiveRecord::RecordInvalid => e
    render_error(e.record.errors.full_messages, :unprocessable_entity)
  end

  def complete
    @step.complete!(actor: current_user)
    update_review_progress
    render json: serialize(@step)
  rescue ActiveRecord::RecordInvalid => e
    render_error(e.record.errors.full_messages, :unprocessable_entity)
  rescue StandardError => e
    render_error(e.message, :unprocessable_entity)
  end

  def reopen
    @step.reopen!(actor: current_user)
    render json: serialize(@step)
  rescue StandardError => e
    render_error(e.message, :unprocessable_entity)
  end

  private

  def set_step
    @step = ReviewStep.includes(:review).find(params[:id])
  end

  def authorize_step
    authorize @step if respond_to?(:authorize)
  end

  def step_params
    params.require(:review_step).permit(:status, :notes, metadata: {}, responses: {})
  end

  def validate_state_transition
    return unless @step.completed? && action_name == 'update'
    render_error('step already completed', :forbidden)
  end

  def update_review_progress
    review = @step.review
    return unless review.review_steps.all?(&:completed?)
    review.update(status: :completed, completed_at: Time.current)
  end

  def serialize(record)
    Api::V1::Reviews::ReviewStepSerializer.new(record).as_json
  end

  def render_error(msg, status)
    render json: { error: msg }, status: status
  end
end
