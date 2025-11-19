class ReviewTemplateStep < ApplicationRecord
  belongs_to :template,
             class_name: 'ReviewTemplate',
             inverse_of: :template_steps

  has_many :review_steps, dependent: :nullify

  enum kind: {
    self_review:      'self_review',
    manager_review:   'manager_review',
    committee_review: 'committee_review',
    final_summary:    'final_summary'
  }

  store_accessor :metadata,
                 :title,
                 :description,
                 :fields,
                 :validation_rules,
                 :notes,
                 :hints

  validates :kind, :title, :position, presence: true
  validates :position, numericality: { greater_than: 0 }
  validates :kind, uniqueness: { scope: :template_id }

  default_scope { order(:position) }

  scope :by_kind, ->(k) { where(kind: k) }
  scope :with_fields, -> { where.not(fields: [nil, '', []]) }

  before_validation :assign_position, on: :create
  before_save :compact_fields

  def next_step
    template.template_steps.where('position > ?', position).first
  end

  def previous_step
    template.template_steps.where('position < ?', position).last
  end

  def reorder!(new_pos)
    transaction do
      template.template_steps
              .where(position: new_pos)
              .update_all(position: position)
      update!(position: new_pos)
    end
  end

  private

  def assign_position
    return if position
    self.position = (template.template_steps.maximum(:position) || 0) + 1
  end

  def compact_fields
    self.fields = fields.compact if fields.respond_to?(:compact)
  end
end
