class Section < ApplicationRecord
  belongs_to :sectionable, polymorphic: true

  mount_uploader :image, ImageUploader

  validates :title, presence: true

  after_save :refresh_reading_time
  after_destroy :refresh_reading_time

  # Абзацы текста разделены пустой строкой
  def paragraphs
    body.to_s.split(/\n{2,}/).map(&:strip).reject(&:blank?)
  end

  def toc_label
    toc_title.presence || title
  end

  def anchor
    "section-#{position}"
  end

  private

  # текст статьи изменился — у неё пересчитывается время чтения
  def refresh_reading_time
    return if destroyed_by_association || !sectionable.respond_to?(:refresh_reading_time!)

    sectionable.refresh_reading_time!
  end
end
