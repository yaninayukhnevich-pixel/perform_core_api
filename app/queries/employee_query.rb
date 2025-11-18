class EmployeeQuery
  def initialize(params)
    @params = params
  end

  def call
    scope = Employee.all
    scope = scope.where(department_id: @params[:department_id]) if @params[:department_id]
    scope = scope.where("first_name ILIKE ? OR last_name ILIKE ?", "%#{@params[:search]}%", "%#{@params[:search]}%") if @params[:search]
    scope.order(created_at: :desc)
  end
end
