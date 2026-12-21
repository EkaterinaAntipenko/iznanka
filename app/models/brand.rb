class Brand < ApplicationRecord
  has_many :items, -> { order(:position, :id) }, dependent: :destroy, inverse_of: :brand
  has_many :articles, dependent: :nullify
  has_many :sections, -> { order(:position, :id) }, as: :sectionable, dependent: :destroy

  mount_uploader :logo, ImageUploader
  mount_uploader :cover, ImageUploader

  validates :name, presence: true
  validates :slug, presence: true, uniqueness: true

  scope :ordered, -> { order(:position, :name) }
  scope :featured, -> { where.not(featured_position: nil).order(:featured_position) }

  def to_param
    slug
  end

  # Категории вещей бренда — для фильтров на странице брендов
  def item_categories
    items.map(&:category).uniq
  end

  # Картинки бренда для правых колонок на странице брендов:
  # сначала вертикальные (обложка, фото разделов, фото на модели), потом фото вещей.
  # Одну и ту же картинку бывает загружают дважды (фото раздела = фото на модели), а адреса
  # у копий разные — поэтому повторы ищем по содержимому файлов
  def gallery_urls
    @gallery_urls ||= begin
      uploads = [ cover, *sections.map(&:image), *items.map(&:model_photo), *items.map(&:photo) ].select(&:url)
      uploads.uniq { |upload| fingerprint(upload) }.map(&:url)
    end
  end

  private

  # Отпечаток содержимого файла. Читать файлы при каждом показе страницы долго,
  # поэтому запоминаем отпечаток, пока запись с этим файлом не изменится
  def fingerprint(upload)
    Rails.cache.fetch([ "fingerprint", upload.path, upload.model.updated_at ]) do
      File.exist?(upload.path) ? Digest::MD5.file(upload.path).hexdigest : upload.path
    end
  end
end
