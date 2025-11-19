class Review < ApplicationRecord
  has_many :steps, class_name: "ReviewStep", dependent: :destroy
  belongs_to :employee
  belongs_to :department

  enum status: { draft: 0, in_progress: 1, completed: 2 }

  def current_step
    steps.order(:position).detect { |s| !s.completed? }
  end
end
