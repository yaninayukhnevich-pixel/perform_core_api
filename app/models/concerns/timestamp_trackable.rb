module TimestampTrackable
  extend ActiveSupport::Concern

  included do
    before_update :track_timestamp_changes
  end

  def track_timestamp_changes
    self.last_modified_at = Time.current if changed?
  end
end
