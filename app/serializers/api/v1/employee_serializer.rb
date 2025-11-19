class EmployeeSerializer
  def initialize(record)
    @record = record
  end

  def self.wrap(collection)
    collection.map { |r| new(r).as_json }
  end

  def as_json
    {
      id: @record.id,
      full_name: @record.full_name,
      email: @record.email,
      position: @record.position,
      department: DepartmentSerializer.new(@record.department).as_json,
      created_at: @record.created_at
    }
  end
end
