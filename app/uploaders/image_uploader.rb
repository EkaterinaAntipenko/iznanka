# Картинки брендов, вещей, статей и разделов. Хранятся в public/uploads.
class ImageUploader < CarrierWave::Uploader::Base
  storage :file

  def store_dir
    "uploads/#{model.class.to_s.underscore}/#{mounted_as}/#{model.id}"
  end

  def extension_allowlist
    %w[jpg jpeg png webp gif svg]
  end
end
