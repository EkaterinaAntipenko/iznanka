class Article < ApplicationRecord
  TOPICS = {
    "material" => "О материале",
    "brand" => "О бренде",
    "creation" => "О создании",
    "item" => "О вещи"
  }.freeze

  belongs_to :brand, optional: true
  has_many :sections, -> { order(:position, :id) }, as: :sectionable, dependent: :destroy

  mount_uploader :cover, ImageUploader

  validates :title, :published_on, presence: true
  validates :slug, presence: true, uniqueness: true
  validates :topic, inclusion: { in: TOPICS.keys }

  scope :recent, -> { order(published_on: :desc, id: :desc) }
  scope :featured, -> { where.not(featured_position: nil).order(:featured_position) }
  scope :regular, -> { where(featured_position: nil) }

  def to_param
    slug
  end

  def topic_name
    TOPICS[topic]
  end

  # Подпись на карточке: бренд, о котором статья
  def label
    brand&.name
  end

  WORDS_PER_MINUTE = 180

  # Время чтения — по числу слов во всех разделах; разделы пересчитывают его сами при сохранении
  def refresh_reading_time!
    words = sections.pluck(:body).sum { |body| body.to_s.split.size }
    update_column(:reading_time, [ (words / WORDS_PER_MINUTE.to_f).ceil, 1 ].max)
  end
end
