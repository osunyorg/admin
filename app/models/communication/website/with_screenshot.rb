module Communication::Website::WithScreenshot
  extend ActiveSupport::Concern

  SCREENSHOTS = {
    screenshot: {
      full_page: false,
      width: 1200 # Largeurs d'affichage max x2 (retina) 600px pour la capture
    },
    screenshot_full_page: {
      full_page: true,
      width: 1600 # Largeurs d'affichage max x2 (retina) 800px pour la pleine page
    }
  }.freeze

  included do
    has_one_attached :screenshot
    has_one_attached :screenshot_full_page
  end

  def screenshot_later
    return if url.blank?
    Communication::Website::ScreenshotJob.perform_later(id)
  end

  def screenshot_safely
    return if url.blank?
    SCREENSHOTS.each do |name, options|
      make_screenshot!(name, **options)
    end
  end

  protected

  def make_screenshot!(name, full_page:, width:)
    io = Screenshot.capture(url, full_page:, width:)
    return if io.nil?
    blob = ActiveStorage::Blob.create_and_upload!(
      io: io,
      filename: "#{name}.png",
      content_type: 'image/png'
    )
    blob.analyze
    attach_screenshot_without_touching_website!(name, blob)
  end

  def attach_screenshot_without_touching_website!(name, blob)
    self.class.no_touching do
      attachment_change = ActiveStorage::Attached::Changes::CreateOne.new(
        name,
        self,
        blob
      )
      attachment_change.save
    end
    update_column :updated_at, Time.current
  end
end
