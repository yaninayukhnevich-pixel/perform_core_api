module Reviews
  class VisibleStepsQuery
    def initialize(review, user)
      @review = review
      @user = user
    end

    def call
      review.steps.select do |step|
        Reviews::StepPolicy.new(user, step).visible?
      end
    end

    private

    attr_reader :review, :user
  end
end
