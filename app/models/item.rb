class Item < ApplicationRecord
  CATEGORIES = {
    "clothing" => "Одежда",
    "accessories" => "Аксессуары",
    "jewelry" => "Украшения",
    "art" => "Арт-объекты",
    "other" => "Другое"
  }.freeze

  belongs_to :brand
  has_many :photos, -> { order(:position, :id) }, class_name: "ItemPhoto", dependent: :destroy, inverse_of: :item

  mount_uploader :photo, ImageUploader
  mount_uploader :model_photo, ImageUploader

  validates :name, presence: true
  validates :slug, presence: true, uniqueness: true
  validates :category, inclusion: { in: CATEGORIES.keys }

  scope :ordered, -> { order(:position, :id) }
  scope :in_calibration, -> { where.not(calibration_position: nil).order(:calibration_position) }

  def to_param
    slug
  end

  def category_name
    CATEGORIES[category]
  end

  # Фото для галереи карточки: отдельные фото вещи, а если их нет — основное
  def gallery_urls
    urls = photos.map { |photo| photo.image.url }
    urls = [ photo.url, model_photo.url ] if urls.empty?
    urls.compact
  end

  # Строки блока «Материал»; пустое поле в макете пишется как «-»
  def material_rows
    {
      "Материал" => material,
      "Принт" => print,
      "Лекала" => pattern,
      "Пол" => gender,
      "Цвет" => color
    }.transform_values { |value| value.presence || "-" }
  end
end
