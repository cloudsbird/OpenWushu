# One set of compulsory routines for one competition group, from one reference book: Junior B (the IWUF
# 1st compulsory routines) or Junior C (the IWUF elementary routines). Routine names repeat across sets,
# so a routine is found by its collection and slug, as in /junior-c/changquan.
class Collection < ApplicationRecord
  include Translatable

  # Also the route constraint in config/routes.rb, so a collection path never shadows another page
  SLUG_FORMAT = /\Ajunior-[a-z]\z/

  has_many :routines, -> { ordered }, dependent: :restrict_with_error, inverse_of: :collection

  translates :name

  validates :slug, presence: true, uniqueness: true, format: { with: SLUG_FORMAT }
  validates :letter, presence: true, format: { with: /\A[A-Z]\z/ }
  validates :name_en, :name_id, :source, presence: true, length: { maximum: 120 }
  validates :ages, length: { maximum: 20 }

  normalizes :name_en, :name_id, :source, :ages, with: ->(value) { value.strip.presence }

  scope :ordered, -> { order(:position, :id) }

  # Where a visitor lands when nothing else says which group they study
  def self.default = ordered.first

  def to_param = slug

  # The group as written in Chinese, always shown: B组, C组
  def name_zh = "#{letter}组"
end
