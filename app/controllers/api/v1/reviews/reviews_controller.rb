class Api::V1::Reviews::ReviewsController < Api::V1::BaseController
  before_action :set_review

  def show
    render json: serialize(@review)
  end

  def update
    authorize @review
    @review.update!(review_params)
    render json: serialize(@review)
  end

  def start
    authorize @review
    @review.update!(status: :in_progress, started_at: Time.current)
    render json: serialize(@review)
  end

  def finish
    authorize @review
    @review.update!(status: :completed, completed_at: Time.current)
    render json: serialize(@review)
  end

  private

  def set_review
    @review = Review.includes(:review_steps).find(params[:id])
    authorize @review
  end

  def serialize(record)
    Api::V1::Reviews::ReviewSerializer.new(record).as_json
  end

  def review_params
    params.require(:review).permit(:status, :notes)
  end
end
