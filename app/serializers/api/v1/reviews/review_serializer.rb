class Api::V1::Reviews::ReviewStepSerializer < BaseSerializer
  attributes :id, :kind, :position, :completed_at, :metadata
end
