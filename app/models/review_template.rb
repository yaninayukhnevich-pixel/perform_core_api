class ReviewTemplate < ApplicationRecord
  has_many :template_steps,
           class_name: "ReviewTemplateStep",
           dependent: :destroy,
           inverse_of: :template

  accepts_nested_attributes_for :template_steps, allow_destroy: true

  enum status: {
    draft: "draft",
    active: "active",
    archived: "archived"
  }, _default: "draft"

  validates :name, presence: true
  validates :version, presence: true, numericality: { greater_than: 0 }

  scope :active_only, -> { where(staclass ReviewTemplate < ApplicationRecord
  has_many :template_steps,
           class_name: 'ReviewTemplateStep',
           dependent: :destroy,
           inverse_of: :template

  accepts_nested_attributes_for :template_steps, allow_destroy: true

  enum status: {
    draft:   'draft',
    active:  'active',
    archived:'archived'
  }, _default: 'draft'

  validates :name, :version, presence: true
  validates :version, numericality: { greater_than: 0 }
  validates :name, uniqueness: { scope: :version }

  scope :active_only, -> { where(status: :active) }
  scope :latest, -> { order(created_at: :desc) }
  scope :by_name, ->(n) { where(name: n) }
  scope :by_status, ->(s) { where(status: s) }

  before_validation :normalize_name
  before_create :set_uuid
  before_save :ensure_single_active_version, if: -> { status_changed? && active? }

  def active_version?
    active? && self.class.where(name: name, status: :active).maximum(:version) == version
  end

  def deactivate!
    update!(status: :archived)
  end

  def activate!
    update!(status: :active)
  end

  private

  def normalize_name
    self.name = name.strip.downcase.gsub(/\s+/, '_') if name
  end

  def set_uuid
    self.internal_ref = SecureRandom.uuid if respond_to?(:internal_ref)
  end

  def ensure_single_active_version
    self.class
      .where(name: name, status: :active)
      .where.not(id: id)
      .update_all(status: :archived)
  end
end
tus: :active) }
  before_save :ensure_single_active_version, if: -> { status_changed? && active? }

  private

  def ensure_single_active_version
    ReviewTemplate
      .where(name: name, status: :active)
      .where.not(id: id)
      .update_all(status: :archived)
  end
end
